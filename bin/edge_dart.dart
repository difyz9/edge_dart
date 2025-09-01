// CLI工具 - 参考 stardust1900 实现
import 'dart:io';
import 'package:args/args.dart';
import 'package:edge_dart/edge_dart.dart';

Future<void> main(List<String> arguments) async {
  final parser = ArgParser()
    ..addOption('text', abbr: 't', help: '要合成的文本')
    ..addOption('file', abbr: 'f', help: '包含要合成文本的文件')
    ..addOption('voice', abbr: 'v', help: '语音名称', defaultsTo: 'zh-CN-XiaoxiaoNeural')
    ..addFlag('list-voices', abbr: 'l', help: '列出可用语音', negatable: false)
    ..addOption('rate', help: '语速 (例如: +10%)', defaultsTo: '+0%')
    ..addOption('volume', help: '音量 (例如: +10%)', defaultsTo: '+0%')
    ..addOption('pitch', help: '音调 (例如: +10Hz)', defaultsTo: '+0Hz')
    ..addOption('output', abbr: 'o', help: '输出音频文件路径', defaultsTo: 'output.mp3')
    ..addOption('subtitles', abbr: 's', help: '字幕文件路径')
    ..addFlag('help', abbr: 'h', help: '显示帮助', negatable: false);

  late ArgResults results;
  try {
    results = parser.parse(arguments);
  } catch (e) {
    print('错误: $e\n');
    print(parser.usage);
    exit(1);
  }

  if (results['help'] == true || arguments.isEmpty) {
    print('Edge Dart - Microsoft Edge TTS 命令行工具\n');
    print('用法: dart run bin/edge_dart.dart [选项]\n');
    print(parser.usage);
    exit(0);
  }

  try {
    // 列出语音
    if (results['list-voices'] == true) {
      print('🎤 获取可用语音列表...');
      final voices = await listVoices();
      print('✅ 找到 ${voices.length} 个语音:\n');
      
      // 按语言分组显示
      final groupedVoices = <String, List<Voice>>{};
      for (final voice in voices) {
        final lang = voice.locale.substring(0, 2);
        groupedVoices.putIfAbsent(lang, () => []).add(voice);
      }
      
      for (final entry in groupedVoices.entries) {
        print('📍 ${entry.key.toUpperCase()} (${entry.value.length} 个语音):');
        for (final voice in entry.value.take(3)) {
          print('  - ${voice.shortName} (${voice.locale})');
        }
        if (entry.value.length > 3) {
          print('  ... 还有 ${entry.value.length - 3} 个');
        }
        print('');
      }
      exit(0);
    }

    // 获取文本
    String text = results['text'] ?? '';
    if (text.isEmpty && results['file'] != null) {
      final file = File(results['file']);
      if (await file.exists()) {
        text = await file.readAsString();
      } else {
        print('❌ 错误: 文件不存在: ${results['file']}');
        exit(1);
      }
    }

    if (text.isEmpty) {
      print('❌ 错误: 请提供文本 (--text) 或文件 (--file)');
      exit(1);
    }

    // 创建 TTS
    print('🎵 开始文本转语音...');
    print('📝 文本: ${text.length > 50 ? '${text.substring(0, 50)}...' : text}');
    print('🎤 语音: ${results['voice']}');
    
    final communicate = Communicate(
      text,
      results['voice'],
      rate: results['rate'],
      volume: results['volume'], 
      pitch: results['pitch'],
    );

    final outputPath = results['output'];
    final subtitlesPath = results['subtitles'];

    // 保存音频和字幕
    await communicate.save(outputPath, metadataPath: subtitlesPath);
    
    print('✅ 转换完成!');
    print('🎵 音频文件: $outputPath');
    if (subtitlesPath != null) {
      print('📝 字幕文件: $subtitlesPath');
    }

  } catch (e) {
    print('❌ 错误: $e');
    exit(1);
  }
}
