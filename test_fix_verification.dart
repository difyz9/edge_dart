#!/usr/bin/env dart

/// 验证语音合成修复的测试脚本
/// 测试中文和英文文本是否能正确合成

import 'dart:io';
import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  print('🔧 === 语音合成修复验证测试 ===');
  
  final testCases = [
    {
      'text': '您好，这是中文语音合成测试。现在应该能正确处理中文字符了。',
      'voice': 'zh-CN-XiaoxiaoNeural',
      'output': 'fix_test_chinese.mp3',
      'description': '中文测试'
    },
    {
      'text': 'Hello, this is an English TTS test. The audio should be clear now.',
      'voice': 'en-US-JennyNeural',
      'output': 'fix_test_english.mp3', 
      'description': '英文测试'
    },
    {
      'text': '混合语言测试：Hello 你好 World 世界！这应该能正确处理。',
      'voice': 'zh-CN-XiaoxiaoNeural',
      'output': 'fix_test_mixed.mp3',
      'description': '混合语言测试'
    }
  ];

  for (final testCase in testCases) {
    print('\\n🎵 ${testCase['description']}...');
    print('📝 文本: ${testCase['text']}');
    
    try {
      final communicate = Communicate(
        testCase['text'] as String,
        testCase['voice'] as String,
      );
      
      final outputFile = testCase['output'] as String;
      await communicate.save(outputFile);
      
      // 检查文件大小
      final file = File(outputFile);
      if (await file.exists()) {
        final size = await file.length();
        print('✅ 成功生成: $outputFile (${(size / 1024).toStringAsFixed(1)} KB)');
        
        if (size < 1024) {
          print('⚠️  警告: 文件太小，可能存在问题');
        }
      } else {
        print('❌ 文件生成失败');
      }
      
    } catch (e) {
      print('❌ 错误: $e');
    }
  }
  
  print('\\n🎉 测试完成！请播放生成的音频文件验证质量。');
}
