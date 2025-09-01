// 高级字幕制作器 - 优化版本
import 'dart:core';
import 'models.dart';

class Subtitle {
  final int index;
  final Duration start;
  final Duration end;
  final String content;

  Subtitle({
    required this.index,
    required this.start,
    required this.end,
    required this.content,
  });

  @override
  String toString() {
    return '${_formatTime(start)} --> ${_formatTime(end)}\n$content\n';
  }

  static String _formatTime(Duration time) {
    final hours = time.inHours.toString().padLeft(2, '0');
    final minutes = (time.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (time.inSeconds % 60).toString().padLeft(2, '0');
    final milliseconds = (time.inMilliseconds % 1000).toString().padLeft(3, '0');
    return '$hours:$minutes:$seconds,$milliseconds';
  }

  static String _formatTimeVtt(Duration time) {
    final hours = time.inHours.toString().padLeft(2, '0');
    final minutes = (time.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (time.inSeconds % 60).toString().padLeft(2, '0');
    final milliseconds = (time.inMilliseconds % 1000).toString().padLeft(3, '0');
    return '$hours:$minutes:$seconds.$milliseconds';
  }
}

class AdvancedSubMaker {
  List<Subtitle> _cues = [];
  int _nextIndex = 1;

  void feed(MetadataChunk chunk) {
    if (chunk.text.trim().isEmpty) return;

    _cues.add(Subtitle(
      index: _nextIndex++,
      start: Duration(microseconds: (chunk.offset ~/ 10)),
      end: Duration(microseconds: ((chunk.offset + chunk.duration) ~/ 10)),
      content: chunk.text.trim(),
    ));
  }

  void mergeCues(int wordsPerCue) {
    if (wordsPerCue <= 1 || _cues.isEmpty) return;

    final newCues = <Subtitle>[];
    var currentCue = _cues.first;
    var currentWords = currentCue.content.split(' ');

    for (var i = 1; i < _cues.length; i++) {
      final nextCue = _cues[i];
      final nextWords = nextCue.content.split(' ');

      if (currentWords.length + nextWords.length <= wordsPerCue) {
        // 合并字幕
        currentWords.addAll(nextWords);
        currentCue = Subtitle(
          index: currentCue.index,
          start: currentCue.start,
          end: nextCue.end,
          content: currentWords.join(' '),
        );
      } else {
        // 保存当前字幕，开始新的
        newCues.add(currentCue);
        currentCue = nextCue;
        currentWords = nextWords;
      }
    }

    newCues.add(currentCue);
    _cues = newCues;
    _reindexCues();
  }

  void _reindexCues() {
    for (var i = 0; i < _cues.length; i++) {
      _cues[i] = Subtitle(
        index: i + 1,
        start: _cues[i].start,
        end: _cues[i].end,
        content: _cues[i].content,
      );
    }
  }

  /// 生成 SRT 格式字幕
  String getSrt() {
    if (_cues.isEmpty) return '';
    
    final buffer = StringBuffer();
    for (final cue in _cues) {
      buffer.writeln('${cue.index}');
      buffer.writeln('${Subtitle._formatTime(cue.start)} --> ${Subtitle._formatTime(cue.end)}');
      buffer.writeln(cue.content);
      buffer.writeln();
    }
    return buffer.toString().trim();
  }

  /// 生成 WebVTT 格式字幕
  String getVtt() {
    if (_cues.isEmpty) return 'WEBVTT\n\n';
    
    final buffer = StringBuffer('WEBVTT\n\n');
    for (final cue in _cues) {
      buffer.writeln('${Subtitle._formatTimeVtt(cue.start)} --> ${Subtitle._formatTimeVtt(cue.end)}');
      buffer.writeln(cue.content);
      buffer.writeln();
    }
    return buffer.toString().trim();
  }

  /// 清除所有字幕条目
  void clear() {
    _cues.clear();
    _nextIndex = 1;
  }

  /// 获取字幕条目数量
  int get length => _cues.length;

  /// 获取所有字幕条目
  List<Subtitle> get cues => List.unmodifiable(_cues);

  @override
  String toString() => getSrt();
}
