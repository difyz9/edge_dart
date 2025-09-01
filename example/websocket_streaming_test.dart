#!/usr/bin/env dart

/// WebSocket streaming functionality test
/// Tests real-time audio streaming and metadata processing

import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  print('🎯 Testing WebSocket Streaming Functionality');
  print('=' * 50);

  // Test 1: Basic streaming
  await testBasicStreaming();
  
  // Test 2: Long text streaming
  await testLongTextStreaming();
  
  // Test 3: Multiple voices streaming
  await testMultipleVoicesStreaming();
  
  // Test 4: Error recovery
  await testErrorRecovery();
  
  print('\n✅ All WebSocket streaming tests completed successfully!');
}

/// Test basic streaming functionality
Future<void> testBasicStreaming() async {
  print('\n🔄 Test 1: Basic Streaming');
  
  final communicate = Communicate(
    'Hello, this is a test of the Edge TTS streaming functionality.',
    'en-US-JennyNeural',
  );

  var audioChunks = 0;
  var metadataChunks = 0;
  var totalAudioBytes = 0;

  await for (final chunk in communicate.stream()) {
    if (chunk is AudioChunk) {
      audioChunks++;
      totalAudioBytes += chunk.data.length;
    } else if (chunk is MetadataChunk) {
      metadataChunks++;
      print('  📍 ${chunk.type}: "${chunk.text}" (${chunk.offset}-${chunk.offset + chunk.duration})');
    }
  }

  print('  🎵 Audio chunks: $audioChunks');
  print('  📝 Metadata chunks: $metadataChunks');
  print('  📊 Total audio bytes: $totalAudioBytes');
  
  if (audioChunks > 0 && metadataChunks > 0 && totalAudioBytes > 1000) {
    print('  ✅ Basic streaming test passed');
  } else {
    throw Exception('Basic streaming test failed: insufficient data received');
  }
}

/// Test long text streaming
Future<void> testLongTextStreaming() async {
  print('\n🔄 Test 2: Long Text Streaming');
  
  final longText = '''
The quick brown fox jumps over the lazy dog. This pangram contains every letter of the alphabet.
Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.
Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.
Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur.
Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.
''';

  final communicate = Communicate(
    longText,
    'en-GB-SoniaNeural',
  );

  var totalDuration = 0;
  var sentenceCount = 0;

  await for (final chunk in communicate.stream()) {
    if (chunk is MetadataChunk && chunk.type == 'SentenceBoundary') {
      sentenceCount++;
      totalDuration = chunk.offset + chunk.duration;
    }
  }

  print('  📏 Sentences processed: $sentenceCount');
  print('  ⏱️ Total duration: ${totalDuration / 10000}ms');
  
  if (sentenceCount >= 5 && totalDuration > 100000) {
    print('  ✅ Long text streaming test passed');
  } else {
    throw Exception('Long text streaming test failed');
  }
}

/// Test multiple voices streaming
Future<void> testMultipleVoicesStreaming() async {
  print('\n🔄 Test 3: Multiple Voices Streaming');
  
  final voices = [
    'en-US-AriaNeural',
    'en-GB-RyanNeural', 
    'en-AU-WilliamNeural',
  ];

  for (final voice in voices) {
    print('  🎤 Testing voice: $voice');
    
    final communicate = Communicate(
      'Testing voice: $voice. This is a quick test.',
      voice,
    );

    var audioReceived = false;
    await for (final chunk in communicate.stream()) {
      if (chunk is AudioChunk && chunk.data.isNotEmpty) {
        audioReceived = true;
        break; // Just verify we can get audio
      }
    }

    if (audioReceived) {
      print('    ✅ Voice $voice works');
    } else {
      throw Exception('Voice $voice failed to produce audio');
    }
  }
  
  print('  ✅ Multiple voices streaming test passed');
}

/// Test error recovery
Future<void> testErrorRecovery() async {
  print('\n🔄 Test 4: Error Recovery');
  
  // Test with potentially problematic text
  final problematicTexts = [
    'Test with special characters: !@#\$%^&*()_+-={}[]|\\:";\'<>?,./~`',
    'Test with numbers: 1234567890 and dates: 2024-01-01',
    'Test with mixed case: UPPER lower MiXeD cAsE',
  ];

  for (final text in problematicTexts) {
    try {
      final communicate = Communicate(
        text,
        'en-US-JennyNeural',
      );

      var success = false;
      await for (final chunk in communicate.stream()) {
        if (chunk is AudioChunk) {
          success = true;
          break;
        }
      }

      if (success) {
        print('  ✅ Handled: "${text.substring(0, 30)}..."');
      } else {
        print('  ⚠️ No audio for: "${text.substring(0, 30)}..."');
      }
    } catch (e) {
      print('  ❌ Failed: "${text.substring(0, 30)}..." - $e');
    }
  }
  
  print('  ✅ Error recovery test completed');
}
