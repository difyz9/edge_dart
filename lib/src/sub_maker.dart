/// Subtitle generation functionality for edge_dart package.

import 'models.dart';

/// Creates subtitles from WordBoundary and SentenceBoundary messages
class SubMaker {
  final List<_SubtitleEntry> _entries = [];
  
  /// Feed a metadata chunk to the subtitle maker
  void feed(MetadataChunk chunk) {
    if (chunk.type == 'WordBoundary' || chunk.type == 'SentenceBoundary') {
      _entries.add(_SubtitleEntry(
        start: chunk.offset,
        end: chunk.offset + chunk.duration,
        content: chunk.text,
      ));
    }
  }
  
  /// Generate SRT format subtitles
  String getSrt() {
    if (_entries.isEmpty) return '';
    
    final buffer = StringBuffer();
    
    for (int i = 0; i < _entries.length; i++) {
      final entry = _entries[i];
      buffer.writeln(i + 1);
      buffer.writeln('${_formatTime(entry.start)} --> ${_formatTime(entry.end)}');
      buffer.writeln(entry.content);
      buffer.writeln();
    }
    
    return buffer.toString();
  }
  
  /// Generate WebVTT format subtitles
  String getVtt() {
    if (_entries.isEmpty) return 'WEBVTT\n\n';
    
    final buffer = StringBuffer('WEBVTT\n\n');
    
    for (int i = 0; i < _entries.length; i++) {
      final entry = _entries[i];
      buffer.writeln('${i + 1}');
      buffer.writeln('${_formatTimeVtt(entry.start)} --> ${_formatTimeVtt(entry.end)}');
      buffer.writeln(entry.content);
      buffer.writeln();
    }
    
    return buffer.toString();
  }
  
  /// Clear all subtitle entries
  void clear() {
    _entries.clear();
  }
  
  /// Get the number of subtitle entries
  int get length => _entries.length;
  
  /// Format time for SRT format (HH:MM:SS,mmm)
  String _formatTime(int ticks) {
    final milliseconds = ticks ~/ 10000; // Convert from 100ns ticks to milliseconds
    final hours = milliseconds ~/ 3600000;
    final minutes = (milliseconds % 3600000) ~/ 60000;
    final seconds = (milliseconds % 60000) ~/ 1000;
    final ms = milliseconds % 1000;
    
    return '${hours.toString().padLeft(2, '0')}:'
           '${minutes.toString().padLeft(2, '0')}:'
           '${seconds.toString().padLeft(2, '0')},'
           '${ms.toString().padLeft(3, '0')}';
  }
  
  /// Format time for WebVTT format (HH:MM:SS.mmm)
  String _formatTimeVtt(int ticks) {
    final milliseconds = ticks ~/ 10000; // Convert from 100ns ticks to milliseconds
    final hours = milliseconds ~/ 3600000;
    final minutes = (milliseconds % 3600000) ~/ 60000;
    final seconds = (milliseconds % 60000) ~/ 1000;
    final ms = milliseconds % 1000;
    
    return '${hours.toString().padLeft(2, '0')}:'
           '${minutes.toString().padLeft(2, '0')}:'
           '${seconds.toString().padLeft(2, '0')}.'
           '${ms.toString().padLeft(3, '0')}';
  }
}

/// Internal class to represent a subtitle entry
class _SubtitleEntry {
  final int start;
  final int end;
  final String content;
  
  const _SubtitleEntry({
    required this.start,
    required this.end,
    required this.content,
  });
}
