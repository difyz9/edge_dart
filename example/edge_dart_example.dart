import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  // Example 1: Basic text-to-speech
  print('Basic TTS example...');
  final communicate = Communicate(
    'Hello, world! This is a test of Microsoft Edge TTS.',
    'en-US-EmmaMultilingualNeural',
  );

  try {
    await communicate.save('hello.mp3');
    print('Audio saved to hello.mp3');
  } catch (e) {
    print('Error: $e');
  }

  // Example 2: List available voices
  print('\nListing available voices...');
  try {
    final voices = await listVoices();
    print('Found ${voices.length} voices');
    
    // Show first 5 voices
    for (int i = 0; i < 5 && i < voices.length; i++) {
      final voice = voices[i];
      print('${voice.shortName} (${voice.gender}) - ${voice.locale}');
    }
  } catch (e) {
    print('Error listing voices: $e');
  }

  // Example 3: Using VoicesManager to find specific voices
  print('\nFinding English female voices...');
  try {
    final voicesManager = await VoicesManager.create();
    final englishFemaleVoices = voicesManager.find(
      language: 'en',
      gender: 'Female',
    );
    
    print('Found ${englishFemaleVoices.length} English female voices:');
    for (final voice in englishFemaleVoices.take(3)) {
      print('- ${voice.shortName} (${voice.locale})');
    }
  } catch (e) {
    print('Error with VoicesManager: $e');
  }

  // Example 4: Streaming with subtitles
  print('\nStreaming example with subtitles...');
  try {
    final streamCommunicate = Communicate(
      'This is a streaming example. Each word will be tracked for subtitles.',
      'en-US-EmmaMultilingualNeural',
      boundary: BoundaryType.wordBoundary,
    );

    final subMaker = SubMaker();
    final audioData = <int>[];

    await for (final chunk in streamCommunicate.stream()) {
      if (chunk is AudioChunk) {
        audioData.addAll(chunk.data);
      } else if (chunk is MetadataChunk) {
        subMaker.feed(chunk);
      }
    }

    print('Collected ${audioData.length} bytes of audio data');
    print('Subtitle entries: ${subMaker.length}');
    
    if (subMaker.length > 0) {
      final srtContent = subMaker.getSrt();
      print('SRT content preview:');
      print(srtContent.split('\n').take(10).join('\n'));
    }
  } catch (e) {
    print('Error with streaming: $e');
  }
}
