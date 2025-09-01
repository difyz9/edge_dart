import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  print('Testing simplified Communicate class...');
  
  // Test Chinese synthesis
  final chineseCommunicate = Communicate(
    '你好，这是一个中文语音合成测试。',
    'zh-CN-XiaoyiNeural',
  );
  
  try {
    await chineseCommunicate.save('test_simplified_chinese.mp3');
    print('✅ Chinese synthesis successful!');
  } catch (e) {
    print('❌ Chinese synthesis failed: $e');
  }
  
  // Test English synthesis  
  final englishCommunicate = Communicate(
    'Hello, this is a test of the simplified implementation.',
    'en-US-EmmaMultilingualNeural',
  );
  
  try {
    await englishCommunicate.save('test_simplified_english.mp3');
    print('✅ English synthesis successful!');
  } catch (e) {
    print('❌ English synthesis failed: $e');
  }
  
  // Test streaming
  print('Testing streaming...');
  final streamCommunicate = Communicate(
    'Testing streaming functionality.',
    'en-US-EmmaMultilingualNeural',
    boundary: BoundaryType.wordBoundary,
  );
  
  try {
    int audioBytes = 0;
    int metadataCount = 0;
    
    await for (final chunk in streamCommunicate.stream()) {
      if (chunk is AudioChunk) {
        audioBytes += chunk.data.length;
      } else if (chunk is MetadataChunk) {
        metadataCount++;
      }
    }
    
    print('✅ Streaming successful! Audio: ${audioBytes} bytes, Metadata: ${metadataCount} chunks');
  } catch (e) {
    print('❌ Streaming failed: $e');
  }
}
