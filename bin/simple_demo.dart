// 简单的文本转语音示例
import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  try {
    print('🎵 基本文本转语音演示');
    
    final communicate = Communicate(
      '你好，这是一个基本的中文文本转语音演示。',
      'zh-CN-XiaoxiaoNeural',
    );
    
    await communicate.save('basic_demo.mp3');
    print('✅ 音频已保存到 basic_demo.mp3');
    
  } catch (e) {
    print('❌ 错误: $e');
  }
}
