<<<<<<< HEAD
# Edge Dart

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Dart](https://img.shields.io/badge/Dart-3.0+-blue.svg)](https://dart.dev/)
[![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20macOS%20%7C%20Linux%20%7C%20Web-lightgrey.svg)](https://dart.dev/)

Microsoft Edge 文本转语音 (TTS) API 的高质量 Dart 实现，支持 500+ 种语音和 40+ 种语言的无缝文本转语音转换。

## ✨ 特性

- 🎤 **500+ 语音**: 访问 Microsoft Edge 完整的语音库
- 🌍 **多语言**: 支持 40+ 种语言和地区，包括中文、英语、日语等
- 🔄 **流式传输**: 实时音频流传输和元数据同步
- 📝 **字幕生成**: 生成 SRT 和 WebVTT 字幕文件
- 🛠️ **命令行工具**: 便于集成的命令行接口
- 🔐 **企业级**: 健壮的 DRM 认证和错误处理
- 🎯 **类型安全**: 完整的 Dart 类型安全和错误处理
- 🚀 **高性能**: 优化的 WebSocket 连接和音频处理

## 🚀 快速开始

### 安装

在您的 `pubspec.yaml` 文件中添加依赖：

```yaml
dependencies:
  edge_dart: ^1.0.0
```

然后运行：

```bash
dart pub get
```

### 基本用法

```dart
import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  // 简单的文本转语音
  final tts = Communicate(
    '你好，世界！这是 Edge TTS 的演示。',
    'zh-CN-XiaoyiNeural',
  );
  
  await tts.save('hello.mp3');
  print('音频保存成功！');
}
```

### 流式传输和元数据

```dart
import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  final tts = Communicate(
    '这是一个流式传输示例，可以实时获取音频数据。',
    'zh-CN-XiaoyiNeural',
    boundary: BoundaryType.wordBoundary,
  );

  await for (final chunk in tts.stream()) {
    if (chunk is AudioChunk) {
      print('音频块: ${chunk.data.length} 字节');
    } else if (chunk is MetadataChunk) {
      print('词语: "${chunk.text}" 在 ${chunk.offset}ms');
    }
  }
}
```

## 📋 命令行接口

Edge Dart 提供了功能强大的命令行工具：

```bash
# 基本语音合成
dart run bin/edge_dart.dart -t "你好世界" -o output.mp3

# 列出所有可用语音
dart run bin/edge_dart.dart --list-voices

# 使用特定语音
dart run bin/edge_dart.dart -t "测试语音" -v zh-CN-XiaoyiNeural -o test.mp3

# 调整语音参数
dart run bin/edge_dart.dart -t "测试参数" --rate +50% --volume +20% --pitch +10Hz

# 生成字幕文件
dart run bin/edge_dart.dart -t "生成字幕测试" -s subtitles.srt

# 从文件读取文本
dart run bin/edge_dart.dart -f input.txt -o output.mp3
```

## 🎤 语音发现和管理

### 列出所有语音

```dart
import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  // 获取所有可用语音
  final voices = await listVoices();
  print('找到 ${voices.length} 个语音');

  // 显示前10个中文语音
  final chineseVoices = voices.where((v) => v.locale.startsWith('zh'));
  for (final voice in chineseVoices.take(10)) {
    print('${voice.shortName} - ${voice.displayName}');
  }
}
```

### 高级语音搜索

```dart
import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  final voicesManager = await VoicesManager.create();
  
  // 查找中文女性语音
  final chineseFemaleVoices = voicesManager.find(
    language: 'zh',
    gender: 'Female',
  );
  
  print('找到 ${chineseFemaleVoices.length} 个中文女性语音：');
  for (final voice in chineseFemaleVoices.take(5)) {
    print('- ${voice.shortName} (${voice.locale})');
  }

  // 查找英语语音
  final englishVoices = voicesManager.find(
    language: 'en',
    locale: 'en-US',
  );
  
  print('找到 ${englishVoices.length} 个美式英语语音');
}
```

## 📝 字幕生成

### 基本字幕生成

```dart
import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  final tts = Communicate(
    '第一句话。第二句话。第三句话。',
    'zh-CN-XiaoyiNeural',
    boundary: BoundaryType.sentenceBoundary,
  );

  final subMaker = SubMaker();
  final audioData = <int>[];

  await for (final chunk in tts.stream()) {
    if (chunk is AudioChunk) {
      audioData.addAll(chunk.data);
    } else if (chunk is MetadataChunk) {
      subMaker.feed(chunk);
    }
  }

  // 保存音频文件
  await File('output.mp3').writeAsBytes(audioData);
  
  // 生成并保存字幕
  final srtContent = subMaker.getSrt();
  await File('subtitles.srt').writeAsString(srtContent);
  
  print('音频和字幕已生成完成！');
}
```

### 高级字幕处理

```dart
import 'package:edge_dart/edge_dart.dart';

Future<void> main() async {
  final tts = Communicate(
    '这是一个高级字幕生成示例，支持多种格式。',
    'zh-CN-XiaoyiNeural',
    boundary: BoundaryType.wordBoundary,
  );

  final advancedSubMaker = AdvancedSubMaker();

  await for (final chunk in tts.stream()) {
    if (chunk is MetadataChunk) {
      advancedSubMaker.feed(chunk);
    }
  }

  // 合并字幕条目（每3个词一组）
  advancedSubMaker.mergeCues(3);

  // 生成 SRT 格式字幕
  final srtContent = advancedSubMaker.getSrt();
  await File('subtitles.srt').writeAsString(srtContent);
  
  // 生成 WebVTT 格式字幕
  final vttContent = advancedSubMaker.getVtt();
  await File('subtitles.vtt').writeAsString(vttContent);
  
  print('多格式字幕生成完成！');
  print('字幕条目数: ${advancedSubMaker.length}');
}
```

## 🔧 API 参考

### Communicate 类

主要的文本转语音类：

```dart
Communicate(
  String text,              // 要合成的文本
  String voice,             // 语音名称 (如 'zh-CN-XiaoyiNeural')
  {
    String rate = '+0%',     // 语速: '+50%', '-20%' 等
    String volume = '+0%',   // 音量: '+20%', '-10%' 等
    String pitch = '+0Hz',   // 音调: '+100Hz', '-50Hz' 等
    BoundaryType boundary = BoundaryType.sentenceBoundary,
  }
)
```

**方法:**
- `Stream<TtsChunk> stream()` - 流式获取音频和元数据
- `Future<void> save(String audioPath, {String? metadataPath})` - 保存到文件

### 语音管理

```dart
// 列出所有可用语音
final voices = await listVoices();

// 高级语音搜索
final manager = await VoicesManager.create();
final results = manager.find(
  language: 'zh',           // 语言代码
  gender: 'Female',         // 'Male' 或 'Female'
  locale: 'zh-CN',         // 特定地区
);
```

### 字幕生成

```dart
// 基本字幕制作器
final subMaker = SubMaker();

// 高级字幕制作器
final advancedSubMaker = AdvancedSubMaker();

// 添加元数据
subMaker.feed(metadataChunk);

// 生成字幕
final srtContent = subMaker.getSrt();    // SRT 格式
final vttContent = subMaker.getVtt();    // WebVTT 格式
```

## 📊 支持的语言和语音

### 中文语音
- **简体中文**: XiaoyiNeural, YunxiNeural, YunjianNeural 等
- **繁体中文 (台湾)**: HsiaoChenNeural, HsiaoYuNeural 等
- **繁体中文 (香港)**: HiuMaanNeural, HiuGaaiNeural 等

### 其他主要语言
- **英语**: 60+ 种变体（美国、英国、澳大利亚、印度等）
- **日语**: 标准日语和地区变体
- **韩语**: 韩国标准语
- **西班牙语**: 西班牙、墨西哥、阿根廷等
- **法语**: 法国、加拿大、比利时、瑞士
- **德语**: 德国、奥地利、瑞士
- **以及 35+ 种其他语言**

## 🛠️ 高级示例

### 自定义语音参数

```dart
final tts = Communicate(
  '这是一个自定义参数的演示。',
  'zh-CN-XiaoyiNeural',
  rate: '+50%',      // 语速加快 50%
  volume: '+20%',    // 音量增加 20%
  pitch: '+100Hz',   // 音调提高 100Hz
);

await tts.save('custom_voice.mp3');
```

### 批量处理文本

```dart
final texts = [
  '第一段文本。',
  '第二段文本。',
  '第三段文本。',
];

for (int i = 0; i < texts.length; i++) {
  final tts = Communicate(texts[i], 'zh-CN-XiaoyiNeural');
  await tts.save('output_$i.mp3');
  print('完成第 ${i + 1} 个文件');
}
```

### 实时音频处理

```dart
final tts = Communicate(
  '这是实时音频处理的演示。',
  'zh-CN-XiaoyiNeural',
);

final audioBuffer = <int>[];

await for (final chunk in tts.stream()) {
  if (chunk is AudioChunk) {
    audioBuffer.addAll(chunk.data);
    
    // 实时处理音频数据
    if (audioBuffer.length > 8192) {
      // 处理音频块...
      print('处理音频块: ${audioBuffer.length} 字节');
      audioBuffer.clear();
    }
  }
}
```

## 📱 平台支持

- ✅ **Windows**: 完全支持
- ✅ **macOS**: 完全支持  
- ✅ **Linux**: 完全支持
- ✅ **Web**: 支持 WebSocket 流式传输
- ✅ **移动端**: Android 和 iOS 兼容

## 🔧 故障排除

### 常见问题

**没有生成音频**
- 检查语音名称拼写
- 确认网络连接
- 确保文本不为空

**WebSocket 连接错误**
- 检查防火墙设置
- 验证网络连接
- 尝试不同的语音/文本组合

**403 禁止访问错误**
- 自动重试机制会处理此问题
- DRM 认证会解决大部分情况

### 性能优化建议

- 重复使用 `VoicesManager` 实例以提高性能
- 对于大段文本使用流式传输
- 正确关闭 WebSocket 连接

## 📈 发展路线图

- [ ] **批量处理**: 支持并行多文本合成
- [ ] **语音克隆**: 自定义语音训练支持
- [ ] **SSML 支持**: 高级 SSML 标记语言
- [ ] **缓存机制**: 语音和认证缓存
- [ ] **插件系统**: 自定义处理器扩展系统

## 🤝 贡献指南

我们欢迎各种形式的贡献！请参阅我们的[贡献指南](CONTRIBUTING.md)了解详情。

1. Fork 本仓库
2. 创建您的功能分支
3. 为新功能添加测试
4. 确保所有测试通过
5. 提交 Pull Request

## 📄 许可证

MIT 许可证 - 详见 [LICENSE](LICENSE) 文件。

## 🙏 致谢

- 受 [edge-tts](https://github.com/rany2/edge-tts) Python 库启发
- Microsoft Edge TTS 服务
- Dart 社区提供的优秀 WebSocket 支持

## 📞 支持

- 📧 **问题反馈**: [GitHub Issues](https://github.com/difyz9/edge_dart/issues)
- 💬 **讨论**: [GitHub Discussions](https://github.com/difyz9/edge_dart/discussions)
- 📖 **文档**: [Wiki](https://github.com/difyz9/edge_dart/wiki)

---

如果您觉得这个项目有用，请考虑给它一个 ⭐ Star！
=======
>>>>>>> dev
