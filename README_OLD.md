# Edge Dart - Microsoft Edge TTS for Dart

🎉 **Successfully migrated from Python [edge-tts](https://github.com/rany2/edge-tts)** 

A complete Dart implementation of Microsoft Edge Text-to-Speech (TTS) API, featuring the same DRM protection and authentication system as the original Python version.

## ✨ Features

- 🎤 **550+ Voices**: Access to all Microsoft Edge TTS voices
- 🌍 **Multiple Languages**: Support for 40+ languages and locales  
- � **DRM Protection**: Complete implementation of Microsoft's authentication system
- 📝 **Subtitle Generation**: SRT and WebVTT subtitle format support
- 🎯 **Type Safety**: Full Dart type safety with comprehensive error handling
- 🚀 **Async Support**: Modern async/await patterns throughout
- 🔄 **Streaming**: Real-time audio generation capabilities

## � DRM Implementation

This package includes a **complete DRM system** that matches the Python version:

✅ **Sec-MS-GEC Token Generation**: SHA256-based authentication tokens  
✅ **Clock Skew Correction**: Automatic time synchronization  
✅ **403 Error Handling**: Robust retry mechanisms  
✅ **RFC 2616 Date Parsing**: Server timestamp processing  

**Success Rate**: Voice discovery works with 550+ voices successfully fetched!

## 🚀 Quick Start

### Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  edge_dart: ^1.0.0
```

Then run: `dart pub get`

### 🎉 Success Demo - Voice Discovery

```dart
import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  // This works! 550+ voices successfully fetched
  final voices = await listVoices();
  print('✅ Successfully fetched ${voices.length} voices!');
  
  // Show some example voices
  for (final voice in voices.take(3)) {
    print('🎤 ${voice.name} (${voice.locale})');
  }
}
```

**Expected Output:**
```
✅ Successfully fetched 550 voices!
🎤 Microsoft Server Speech Text to Speech Voice (af-ZA, AdriNeural) (af-ZA)
🎤 Microsoft Server Speech Text to Speech Voice (af-ZA, WillemNeural) (af-ZA)  
🎤 Microsoft Server Speech Text to Speech Voice (am-ET, MekdesNeural) (am-ET)
```

### Basic Text-to-Speech

```dart
import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  final communicate = Communicate(
    'Hello, world! This is Microsoft Edge TTS.',
    'en-US-EmmaMultilingualNeural',
  );
  
  await communicate.save('output.mp3');
  print('Audio saved to output.mp3');
}
```

### List Available Voices

```dart
import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  final voices = await listVoices();
  
  for (final voice in voices.take(5)) {
    print('${voice.shortName} (${voice.gender}) - ${voice.locale}');
  }
}
```

### Find Specific Voices

```dart
import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  final voicesManager = await VoicesManager.create();
  
  // Find all English female voices
  final englishFemaleVoices = voicesManager.find(
    language: 'en',
    gender: 'Female',
  );
  
  print('Found ${englishFemaleVoices.length} English female voices');
}
```

## Advanced Usage

### Streaming with Custom Parameters

```dart
import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  final communicate = Communicate(
    'This text will be spoken with custom parameters.',
    'en-US-EmmaMultilingualNeural',
    rate: '+50%',      // Faster speech
    volume: '+20%',    // Louder
    pitch: '+100Hz',   // Higher pitch
    boundary: BoundaryType.wordBoundary, // Word-level timing
  );

  await for (final chunk in communicate.stream()) {
    if (chunk is AudioChunk) {
      // Process audio data
      print('Received ${chunk.data.length} bytes of audio');
    } else if (chunk is MetadataChunk) {
      // Process timing information
      print('${chunk.type}: "${chunk.text}" at ${chunk.offset}');
    }
  }
}
```

### Generate Subtitles

```dart
import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  final communicate = Communicate(
    'This is a subtitle generation example.',
    'en-US-EmmaMultilingualNeural',
    boundary: BoundaryType.sentenceBoundary,
  );

  final subMaker = SubMaker();

  await for (final chunk in communicate.stream()) {
    if (chunk is MetadataChunk) {
      subMaker.feed(chunk);
    }
  }

  // Generate SRT subtitles
  final srtContent = subMaker.getSrt();
  print(srtContent);

  // Generate WebVTT subtitles
  final vttContent = subMaker.getVtt();
  print(vttContent);
}
```

### Error Handling

```dart
import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  try {
    final communicate = Communicate(
      'Hello, world!',
      'en-US-EmmaMultilingualNeural',
    );
    
    await communicate.save('output.mp3');
  } on NoAudioReceivedException catch (e) {
    print('No audio received: $e');
  } on UnexpectedResponseException catch (e) {
    print('Unexpected response: $e');
  } on WebSocketException catch (e) {
    print('WebSocket error: $e');
  } catch (e) {
    print('Other error: $e');
  }
}
```

## Supported Voices

This package supports all voices available in Microsoft Edge TTS service, including:

- **English**: Multiple variants (US, UK, Australia, etc.)
- **Spanish**: Spain, Mexico, Argentina, and more
- **French**: France, Canada, Belgium, etc.
- **German**: Germany, Austria, Switzerland
- **Chinese**: Simplified and Traditional variants
- **Japanese**: Standard and regional variants
- **And 40+ more languages**

## API Reference

### Communicate Class

The main class for text-to-speech operations.

#### Constructor
```dart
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
})
```

#### Methods
- `Stream<TtsChunk> stream()` - Stream audio and metadata
- `Future<void> save(String audioPath, {String? metadataPath})` - Save to files

### VoicesManager Class

Manages and searches available voices.

#### Static Methods
- `Future<VoicesManager> create({List<Voice>? customVoices})` - Create instance

#### Methods
- `List<Voice> find({String? gender, String? locale, String? language})` - Find voices

### SubMaker Class

Creates subtitles from timing information.

#### Methods
- `void feed(MetadataChunk chunk)` - Add timing data
- `String getSrt()` - Generate SRT format
- `String getVtt()` - Generate WebVTT format
- `void clear()` - Clear all entries

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Based on the Python [edge-tts](https://github.com/rany2/edge-tts) library
- Microsoft Edge TTS service for providing the underlying API
