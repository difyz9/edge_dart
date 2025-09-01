/// Communication class for edge_dart package.
/// 
/// This class provides text-to-speech functionality using Microsoft Edge TTS service.
/// The implementation follows the Python edge-tts structure for consistency.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:uuid/uuid.dart';

import 'constants.dart';
import 'drm.dart';
import 'models.dart';
import 'exceptions.dart';

/// Main class for communicating with Microsoft Edge TTS service.
///
/// This class handles text-to-speech synthesis by connecting to Microsoft's
/// Edge TTS service via WebSocket. It supports streaming audio output and
/// metadata extraction.
class Communicate {
  late final TtsConfig _ttsConfig;
  late final List<String> _texts;
  late final CommunicateState _state;

  /// Create a new Communicate instance.
  ///
  /// [text] - The text to be synthesized
  /// [voice] - Voice name (e.g., 'zh-CN-XiaoyiNeural')  
  /// [rate] - Speech rate (e.g., '+0%', '+50%', '-20%')
  /// [volume] - Speech volume (e.g., '+0%', '+50%', '-20%')
  /// [pitch] - Speech pitch (e.g., '+0Hz', '+200Hz', '-100Hz')
  /// [boundary] - Boundary type for metadata
  Communicate(
    String text,
    String voice, {
    String rate = '+0%',
    String volume = '+0%',
    String pitch = '+0Hz',
    BoundaryType boundary = BoundaryType.sentenceBoundary,
    String? proxy,
    Duration connectTimeout = const Duration(seconds: 10),
    Duration receiveTimeout = const Duration(seconds: 60),
  }) {
    // Validate and store TTS configuration
    _ttsConfig = TtsConfig(
      voice: voice,
      rate: rate,
      volume: volume,
      pitch: pitch,
      boundary: boundary,
    );

    // Process and split text
    final cleanedText = _removeIncompatibleCharacters(text);
    final escapedText = _escapeText(cleanedText);
    _texts = _splitTextByLength(escapedText, 4096);

    // Initialize state
    _state = CommunicateState();
  }

  /// Stream audio and metadata from the service.
  ///
  /// Yields [TtsChunk] objects containing either audio data or metadata.
  /// This is the main method for getting TTS output.
  Stream<TtsChunk> stream() async* {
    if (_state.streamWasCalled) {
      throw StateError('stream can only be called once.');
    }
    _state.streamWasCalled = true;

    for (final textChunk in _texts) {
      _state.partialText = textChunk;
      
      await for (final chunk in _streamSingle()) {
        yield chunk;
      }
    }
  }

  /// Save audio to file and optionally save metadata to another file.
  ///
  /// [audioPath] - Path where the audio file will be saved
  /// [metadataPath] - Optional path where metadata will be saved as JSON lines
  Future<void> save(
    String audioPath, {
    String? metadataPath,
  }) async {
    final audioFile = File(audioPath);
    final audioSink = audioFile.openWrite();
    
    IOSink? metadataSink;
    if (metadataPath != null) {
      metadataSink = File(metadataPath).openWrite();
    }

    try {
      await for (final chunk in stream()) {
        if (chunk is AudioChunk) {
          audioSink.add(chunk.data);
        } else if (chunk is MetadataChunk && metadataSink != null) {
          metadataSink.writeln(json.encode({
            'type': chunk.type,
            'offset': chunk.offset,
            'duration': chunk.duration,
            'text': chunk.text,
          }));
        }
      }
    } finally {
      await audioSink.close();
      if (metadataSink != null) {
        await metadataSink.close();
      }
    }
  }

  /// Internal method to stream from a single text chunk
  Stream<TtsChunk> _streamSingle() async* {
    bool audioReceived = false;
    
    try {
      yield* _attemptStream();
      audioReceived = true;
    } on WebSocketException catch (e) {
      if (e.message.contains('403')) {
        // Retry once for 403 errors
        await Future.delayed(Duration(milliseconds: 200));
        yield* _attemptStream();
        audioReceived = true;
      } else {
        throw NoAudioReceivedException('WebSocket error: ${e.message}');
      }
    } catch (e) {
      throw NoAudioReceivedException('Connection failed: $e');
    }
    
    if (!audioReceived) {
      throw NoAudioReceivedException(
        'No audio was received. Please verify that your parameters are correct.',
      );
    }
  }

  /// Attempt to establish stream connection
  Stream<TtsChunk> _attemptStream() async* {
    bool audioReceived = false;
    WebSocket? webSocket;
    
    try {
      final uri = Uri.parse('$wssUrl&ConnectionId=${_generateConnectionId()}'
          '&Sec-MS-GEC=${DRM.generateSecMsGec()}'
          '&Sec-MS-GEC-Version=$secMsGecVersion');

      // Create WebSocket connection
      webSocket = await WebSocket.connect(
        uri.toString(),
        headers: {
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/$chromiumFullVersion Safari/537.36 Edg/$chromiumFullVersion',
          'Origin': 'chrome-extension://jdiccldimpdaibmpdkjnbmckianbfold',
        },
      );

      // Send configuration request
      await _sendConfigRequest(webSocket);
      
      // Send SSML request
      await _sendSsmlRequest(webSocket);

      await for (final message in webSocket) {
        if (message is String) {
          // Handle text messages (metadata)
          final chunk = _parseTextMessage(message);
          if (chunk != null) {
            yield chunk;
          } else {
            // Check if this was a turn.end message
            if (message.contains('Path:turn.end')) {
              break; // Exit the loop to send next SSML request
            }
          }
        } else if (message is List<int>) {
          // Handle binary messages (audio)
          final chunk = _parseBinaryMessage(Uint8List.fromList(message));
          if (chunk != null) {
            audioReceived = true;
            yield chunk;
          }
        } else {
          print('Received unexpected message type: ${message.runtimeType}');
        }
      }

      if (!audioReceived) {
        throw NoAudioReceivedException(
            'No audio was received. Please verify that your parameters are correct.');
      }

      // Update offset compensation for next chunk
      _state.offsetCompensation = _state.lastDurationOffset + 8750000;

    } catch (e) {
      if (e is EdgeTtsException) rethrow;
      throw WebSocketException('WebSocket error: $e');
    } finally {
      await webSocket?.close();
    }
  }

  /// Send configuration request
  Future<void> _sendConfigRequest(WebSocket webSocket) async {
    final wordBoundary = _ttsConfig.boundary == BoundaryType.wordBoundary;
    final wd = wordBoundary ? 'true' : 'false';
    final sq = wordBoundary ? 'false' : 'true';

    final config = 'X-Timestamp:${_dateToString()}\r\n'
        'Content-Type:application/json; charset=utf-8\r\n'
        'Path:speech.config\r\n\r\n'
        '{"context":{"synthesis":{"audio":{"metadataoptions":{'
        '"sentenceBoundaryEnabled":"$sq","wordBoundaryEnabled":"$wd"'
        '},'
        '"outputFormat":"audio-24khz-48kbitrate-mono-mp3"'
        '}}}}\r\n';

    webSocket.add(config);
  }

  /// Send SSML request to the service
  Future<void> _sendSsmlRequest(WebSocket webSocket) async {
    final ssml = _createSsml(_ttsConfig, _state.partialText);
    final requestId = _generateConnectionId();
    final timestamp = _dateToString();

    final request = 'X-RequestId:$requestId\r\n'
        'Content-Type:application/ssml+xml\r\n'
        'X-Timestamp:${timestamp}Z\r\n'
        'Path:ssml\r\n\r\n'
        '$ssml';

    webSocket.add(request);
  }

  /// Parse text message (metadata)
  TtsChunk? _parseTextMessage(String message) {
    // Split headers and data
    final headerEndIndex = message.indexOf('\r\n\r\n');
    if (headerEndIndex == -1) return null;
    
    final headerString = message.substring(0, headerEndIndex);
    final data = message.substring(headerEndIndex + 4);
    
    final headers = _parseHeaders(headerString);
    final path = headers['Path'];

    if (path == 'audio.metadata') {
      try {
        final metadata = json.decode(data);
        final metadataList = metadata['Metadata'] as List;
        
        for (final metaObj in metadataList) {
          final metaType = metaObj['Type'];
          if (metaType == 'WordBoundary' || metaType == 'SentenceBoundary') {
            final metaData = metaObj['Data'];
            final currentOffset = (metaData['Offset'] as int) + _state.offsetCompensation.round();
            final duration = metaData['Duration'] as int;
            
            // Update last duration offset for next SSML request
            _state.lastDurationOffset = (currentOffset + duration).toDouble();
            
            return MetadataChunk(
              type: metaType,
              offset: currentOffset,
              duration: duration,
              text: metaData['text']['Text'] as String,
            );
          } else if (metaType == 'SessionEnd') {
            // Session end, continue processing
            continue;
          } else {
            throw UnknownResponseException('Unknown metadata type: $metaType');
          }
        }
        throw UnexpectedResponseException('No WordBoundary metadata found');
      } catch (e) {
        if (e is EdgeTtsException) rethrow;
        throw UnexpectedResponseException('Failed to parse metadata: $e');
      }
    } else if (path == 'turn.end') {
      // Update offset compensation for next SSML request  
      _state.offsetCompensation = _state.lastDurationOffset + 8750000;
      return null;
    } else if (path == 'response' || path == 'turn.start') {
      // These are expected paths that don't need processing
      return null;
    } else {
      throw UnknownResponseException('Unknown path received: $path');
    }
  }

  /// Parse binary message (audio data)
  AudioChunk? _parseBinaryMessage(Uint8List data) {
    // Message is too short to contain header length
    if (data.length < 2) {
      throw UnexpectedResponseException(
          'Binary message is missing header length.');
    }

    // The first two bytes contain the header length in big-endian format
    final headerLength = (data[0] << 8) | data[1];
    if (headerLength > data.length - 2) {
      throw UnexpectedResponseException(
          'Header length is greater than remaining message length.');
    }

    // Extract header and audio data
    final headerBytes = data.sublist(2, 2 + headerLength);
    final audioData = data.sublist(2 + headerLength);
    
    // Parse headers from the binary header section
    final headerString = String.fromCharCodes(headerBytes);
    final headers = _parseHeaders(headerString);
    
    // Check if this is an audio message
    if (headers['Path'] != 'audio') {
      throw UnexpectedResponseException(
          'Binary message path is not audio, got: ${headers['Path']}');
    }

    // Check content type
    final contentType = headers['Content-Type'];
    if (contentType != null && contentType != 'audio/mpeg') {
      throw UnexpectedResponseException(
          'Unexpected Content-Type: $contentType, expected audio/mpeg');
    }

    // At termination of stream, service sends binary message with no Content-Type
    if (contentType == null) {
      return audioData.isEmpty ? null : throw UnexpectedResponseException(
          'Received binary message with no Content-Type but with data.');
    }

    // If we have Content-Type but no data, this is unexpected
    if (audioData.isEmpty) {
      throw UnexpectedResponseException(
          'Received binary message with Content-Type but missing audio data.');
    }

    return AudioChunk(audioData);
  }

  /// Parse headers from string
  Map<String, String> _parseHeaders(String headerString) {
    final headers = <String, String>{};
    for (final line in headerString.split('\r\n')) {
      final colonIndex = line.indexOf(':');
      if (colonIndex > 0) {
        final key = line.substring(0, colonIndex);
        final value = line.substring(colonIndex + 1);
        headers[key] = value;
      }
    }
    return headers;
  }

  /// Create SSML from configuration and text
  String _createSsml(TtsConfig config, String text) {
    // Auto-detect language from voice
    String xmlLang = 'en-US';
    
    final voiceMatch = RegExp(r'^([a-z]{2,})-([A-Z]{2,})-(.+Neural)$').firstMatch(config.voice);
    if (voiceMatch != null) {
      final lang = voiceMatch.group(1)!;
      final region = voiceMatch.group(2)!;
      xmlLang = '$lang-$region';
    }
    
    return "<speak version='1.0' xmlns='http://www.w3.org/2001/10/synthesis' xml:lang='$xmlLang'>"
        "<voice name='${config.voice}'>"
        "<prosody pitch='${config.pitch}' rate='${config.rate}' volume='${config.volume}'>"
        "$text"
        "</prosody>"
        "</voice>"
        "</speak>";
  }

  /// Remove characters incompatible with TTS
  String _removeIncompatibleCharacters(String text) {
    final result = StringBuffer();
    
    for (final codeUnit in text.runes) {
      // Filter control characters but keep essential whitespace
      if ((codeUnit >= 0 && codeUnit <= 8) ||
          (codeUnit >= 11 && codeUnit <= 12) ||
          (codeUnit >= 14 && codeUnit <= 31)) {
        result.write(' ');
      } else {
        result.writeCharCode(codeUnit);
      }
    }
    
    return result.toString()
        .replaceAll('\t', ' ')
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Escape text for XML
  String _escapeText(String text) {
    return text
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&apos;');
  }

  /// Split text by character length (safer for Unicode)
  List<String> _splitTextByLength(String text, int maxLength) {
    final chunks = <String>[];
    
    for (int i = 0; i < text.length; i += maxLength) {
      final end = (i + maxLength < text.length) ? i + maxLength : text.length;
      chunks.add(text.substring(i, end));
    }
    
    return chunks;
  }

  /// Generate connection ID
  String _generateConnectionId() {
    return const Uuid().v4().replaceAll('-', '').toUpperCase();
  }

  /// Generate JavaScript-style date string
  String _dateToString() {
    final now = DateTime.now().toUtc();
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                   'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    
    final weekday = weekdays[now.weekday - 1];
    final month = months[now.month - 1];
    
    return '$weekday $month '
           '${now.day.toString().padLeft(2, '0')} ${now.year} '
           '${now.hour.toString().padLeft(2, '0')}:'
           '${now.minute.toString().padLeft(2, '0')}:'
           '${now.second.toString().padLeft(2, '0')} '
           'GMT+0000 (Coordinated Universal Time)';
  }
}
