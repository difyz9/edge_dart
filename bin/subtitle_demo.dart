// 字幕生成演示
import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  try {
    print('📝 字幕生成演示');
    
    final communicate = Communicate(
      '第一句话。第二句话。第三句话。这是一个字幕生成的演示。',
      'zh-CN-XiaoxiaoNeural',
      boundary: BoundaryType.sentenceBoundary,
    );

    final subMaker = AdvancedSubMaker();

    await for (final chunk in communicate.stream()) {
      if (chunk is MetadataChunk) {
        subMaker.feed(chunk);
      }
    }

    // 生成不同格式的字幕
    print('\n📄 SRT 字幕:');
    print(subMaker.getSrt());
    
    print('\n📄 WebVTT 字幕:');
    print(subMaker.getVtt());
    
    print('\n✅ 字幕生成完成，共 ${subMaker.length} 个条目');
    
  } catch (e) {
    print('❌ 错误: $e');
  }
}
