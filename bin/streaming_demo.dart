// 流式传输演示
import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  try {
    print('🎵 流式传输演示');
    
    final communicate = Communicate(
      '这是一个流式传输演示，展示实时音频块和元数据同步。',
      'zh-CN-YunyangNeural',
      rate: '+20%',
      volume: '+10%',
    );

    var audioChunks = 0;
    var totalBytes = 0;

    await for (final chunk in communicate.stream()) {
      if (chunk is AudioChunk) {
        audioChunks++;
        totalBytes += chunk.data.length;
        print('🎵 音频块 $audioChunks: ${chunk.data.length} 字节');
      } else if (chunk is MetadataChunk) {
        print('📍 "${chunk.text}" 在 ${chunk.offset / 10000}ms');
      }
    }

    print('📊 总计: $audioChunks 个音频块, $totalBytes 字节');
    
  } catch (e) {
    print('❌ 错误: $e');
  }
}
