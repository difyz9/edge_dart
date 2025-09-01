/// Data models for edge_dart package.

/// Boundary type for TTS chunks
enum BoundaryType {
  wordBoundary('WordBoundary'),
  sentenceBoundary('SentenceBoundary');

  const BoundaryType(this.value);
  final String value;
}

/// TTS configuration class
class TtsConfig {
  final String voice;
  final String rate;
  final String volume;
  final String pitch;
  final BoundaryType boundary;

  TtsConfig({
    required this.voice,
    this.rate = '+0%',
    this.volume = '+0%',
    this.pitch = '+0Hz',
    this.boundary = BoundaryType.sentenceBoundary,
  }) {
    _validateParameters();
  }

  void _validateParameters() {
    // Validate rate parameter
    if (!RegExp(r'^[+-]\d+%$').hasMatch(rate)) {
      throw ArgumentError('Invalid rate: $rate');
    }

    // Validate volume parameter
    if (!RegExp(r'^[+-]\d+%$').hasMatch(volume)) {
      throw ArgumentError('Invalid volume: $volume');
    }

    // Validate pitch parameter
    if (!RegExp(r'^[+-]\d+Hz$').hasMatch(pitch)) {
      throw ArgumentError('Invalid pitch: $pitch');
    }

    // Process voice format
    final voiceMatch = RegExp(r'^([a-z]{2,})-([A-Z]{2,})-(.+Neural)$').firstMatch(voice);
    if (voiceMatch != null) {
      // Convert to Microsoft format - validation only
      final name = voiceMatch.group(3)!;
      
      if (name.contains('-')) {
        // Additional validation for compound names
      }
      
      // This would be converted to the full Microsoft format in real usage
    }
  }

  /// Get the full Microsoft voice name
  String get fullVoiceName {
    final voiceMatch = RegExp(r'^([a-z]{2,})-([A-Z]{2,})-(.+Neural)$').firstMatch(voice);
    if (voiceMatch != null) {
      final lang = voiceMatch.group(1)!;
      final region = voiceMatch.group(2)!;
      var name = voiceMatch.group(3)!;
      
      if (name.contains('-')) {
        final regionParts = region.split('-');
        final nameParts = name.split('-');
        return 'Microsoft Server Speech Text to Speech Voice'
            ' (${regionParts.first}-${regionParts.last}, ${nameParts.last})';
      }
      
      return 'Microsoft Server Speech Text to Speech Voice ($lang-$region, $name)';
    }
    return voice;
  }
}

/// Represents a TTS chunk (audio or metadata)
abstract class TtsChunk {
  final String type;
  const TtsChunk(this.type);
}

/// Audio chunk containing audio data
class AudioChunk extends TtsChunk {
  final List<int> data;
  
  const AudioChunk(this.data) : super('audio');
}

/// Metadata chunk for word/sentence boundaries
class MetadataChunk extends TtsChunk {
  final int offset;
  final int duration;
  final String text;
  
  const MetadataChunk({
    required String type,
    required this.offset,
    required this.duration,
    required this.text,
  }) : super(type);
}

/// Voice information from the API
class Voice {
  final String name;
  final String shortName;
  final String gender;
  final String locale;
  final String suggestedCodec;
  final String friendlyName;
  final String status;
  final VoiceTag voiceTag;
  
  Voice({
    required this.name,
    required this.shortName,
    required this.gender,
    required this.locale,
    required this.suggestedCodec,
    required this.friendlyName,
    required this.status,
    required this.voiceTag,
  });

  factory Voice.fromJson(Map<String, dynamic> json) {
    return Voice(
      name: json['Name'] ?? '',
      shortName: json['ShortName'] ?? '',
      gender: json['Gender'] ?? '',
      locale: json['Locale'] ?? '',
      suggestedCodec: json['SuggestedCodec'] ?? '',
      friendlyName: json['FriendlyName'] ?? '',
      status: json['Status'] ?? '',
      voiceTag: VoiceTag.fromJson(json['VoiceTag'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() => {
    'Name': name,
    'ShortName': shortName,
    'Gender': gender,
    'Locale': locale,
    'SuggestedCodec': suggestedCodec,
    'FriendlyName': friendlyName,
    'Status': status,
    'VoiceTag': voiceTag.toJson(),
  };

  String get language => locale.split('-').first;
}

/// Voice tag information
class VoiceTag {
  final List<String> contentCategories;
  final List<String> voicePersonalities;
  
  VoiceTag({
    required this.contentCategories,
    required this.voicePersonalities,
  });

  factory VoiceTag.fromJson(Map<String, dynamic> json) {
    return VoiceTag(
      contentCategories: List<String>.from(json['ContentCategories'] ?? []),
      voicePersonalities: List<String>.from(json['VoicePersonalities'] ?? []),
    );
  }

  Map<String, dynamic> toJson() => {
    'ContentCategories': contentCategories,
    'VoicePersonalities': voicePersonalities,
  };
}

/// State information for communication
class CommunicateState {
  String partialText;  // 改为String类型
  double offsetCompensation;
  double lastDurationOffset;
  bool streamWasCalled;
  
  CommunicateState({
    this.partialText = '',  // 默认为空字符串
    this.offsetCompensation = 0.0,
    this.lastDurationOffset = 0.0,
    this.streamWasCalled = false,
  });
}
