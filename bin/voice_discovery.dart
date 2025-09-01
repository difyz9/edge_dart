// 语音发现演示
import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  try {
    print('🎤 语音发现演示');
    
    // 获取所有语音
    final voices = await listVoices();
    print('✅ 发现 ${voices.length} 个语音');
    
    // 创建语音管理器
    final voicesManager = await VoicesManager.create();
    
    // 查找中文女性语音
    final chineseFemaleVoices = voicesManager.find(
      language: 'zh',
      gender: 'Female',
    );
    
    print('\n👩 中文女性语音 (${chineseFemaleVoices.length} 个):');
    for (final voice in chineseFemaleVoices.take(5)) {
      print('  ${voice.shortName} - ${voice.friendlyName}');
    }
    
    // 查找英语语音
    final englishVoices = voicesManager.find(language: 'en');
    print('\n🇺🇸 英语语音 (${englishVoices.length} 个):');
    for (final voice in englishVoices.take(5)) {
      print('  ${voice.shortName} - ${voice.locale}');
    }
    
    // 按地区统计
    final localeStats = <String, int>{};
    for (final voice in voices) {
      final locale = voice.locale.substring(0, 5); // 取前5个字符如 zh-CN
      localeStats[locale] = (localeStats[locale] ?? 0) + 1;
    }
    
    print('\n📊 地区分布 (前10):');
    final sortedStats = localeStats.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    for (final entry in sortedStats.take(10)) {
      print('  ${entry.key}: ${entry.value} 个语音');
    }
    
  } catch (e) {
    print('❌ 错误: $e');
  }
}
