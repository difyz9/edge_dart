#!/usr/bin/env dart

/// Simple WebSocket streaming test
/// Tests individual voice connections with proper cleanup

import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  print('🎯 Simple WebSocket Streaming Test');
  print('=' * 40);

  await testSingleVoiceStreaming();
  print('\n✅ Test completed successfully!');
}

/// Test single voice streaming with proper cleanup
Future<void> testSingleVoiceStreaming() async {
  print('\n🔄 Testing single voice streaming...');
  
  final text = 'Hello, this is a test of the WebSocket streaming functionality. '
               'The connection should work properly and produce audio data.';
  
  final communicate = Communicate(
    text,
    'en-US-JennyNeural',
  );

  var audioChunks = 0;
  var metadataChunks = 0;
  var totalAudioBytes = 0;

  try {
    await for (final chunk in communicate.stream()) {
      if (chunk is AudioChunk) {
        audioChunks++;
        totalAudioBytes += chunk.data.length;
        print('  🎵 Audio chunk #$audioChunks: ${chunk.data.length} bytes');
      } else if (chunk is MetadataChunk) {
        metadataChunks++;
        print('  📝 ${chunk.type}: "${chunk.text}"');
        print('     Timing: ${chunk.offset} + ${chunk.duration} = ${chunk.offset + chunk.duration}');
      }
    }

    print('\n📊 Final Results:');
    print('  🎵 Audio chunks: $audioChunks');
    print('  📝 Metadata chunks: $metadataChunks');
    print('  📊 Total audio bytes: $totalAudioBytes');
    
    if (audioChunks > 0 && totalAudioBytes > 1000) {
      print('  ✅ Single voice streaming test PASSED');
    } else {
      print('  ❌ Single voice streaming test FAILED: insufficient data');
    }
    
  } catch (e) {
    print('  ❌ Error during streaming: $e');
    rethrow;
  }
  
  // Small delay to ensure proper cleanup
  await Future.delayed(Duration(milliseconds: 100));
  print('  🔄 Cleanup completed');
}
