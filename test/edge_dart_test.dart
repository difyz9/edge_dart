import 'package:edge_dart/edge_dart.dart';
import 'package:test/test.dart';

void main() {
  group('EdgeDart Tests', () {
    test('TtsConfig validation', () {
      // Test valid configuration
      expect(() => TtsConfig(voice: 'en-US-EmmaMultilingualNeural'), 
             returnsNormally);
      
      // Test invalid rate
      expect(() => TtsConfig(
        voice: 'en-US-EmmaMultilingualNeural',
        rate: 'invalid',
      ), throwsArgumentError);
      
      // Test invalid volume
      expect(() => TtsConfig(
        voice: 'en-US-EmmaMultilingualNeural',
        volume: 'invalid',
      ), throwsArgumentError);
      
      // Test invalid pitch
      expect(() => TtsConfig(
        voice: 'en-US-EmmaMultilingualNeural',
        pitch: 'invalid',
      ), throwsArgumentError);
    });

    test('Voice model creation', () {
      final voiceData = {
        'Name': 'Microsoft Server Speech Text to Speech Voice (en-US, EmmaMultilingualNeural)',
        'ShortName': 'en-US-EmmaMultilingualNeural',
        'Gender': 'Female',
        'Locale': 'en-US',
        'SuggestedCodec': 'audio-24khz-48kbitrate-mono-mp3',
        'FriendlyName': 'Microsoft Emma Multilingual Online (Natural) - English (United States)',
        'Status': 'GA',
        'VoiceTag': {
          'ContentCategories': ['General'],
          'VoicePersonalities': ['Friendly', 'Positive']
        }
      };

      final voice = Voice.fromJson(voiceData);
      expect(voice.shortName, equals('en-US-EmmaMultilingualNeural'));
      expect(voice.gender, equals('Female'));
      expect(voice.language, equals('en'));
      expect(voice.voiceTag.contentCategories, contains('General'));
    });

    test('SubMaker functionality', () {
      final subMaker = SubMaker();
      
      // Add some test metadata
      subMaker.feed(MetadataChunk(
        type: 'WordBoundary',
        offset: 0,
        duration: 5000000,
        text: 'Hello',
      ));
      
      subMaker.feed(MetadataChunk(
        type: 'WordBoundary',
        offset: 5000000,
        duration: 5000000,
        text: 'World',
      ));

      expect(subMaker.length, equals(2));
      
      final srt = subMaker.getSrt();
      expect(srt, contains('Hello'));
      expect(srt, contains('World'));
      expect(srt, contains('-->'));
    });

    test('Communicate instantiation', () {
      expect(() => Communicate(
        'Hello, world!',
        'en-US-EmmaMultilingualNeural',
      ), returnsNormally);
      
      expect(() => Communicate(
        'Hello, world!',
        'en-US-EmmaMultilingualNeural',
        rate: '+50%',
        volume: '-20%',
        pitch: '+100Hz',
      ), returnsNormally);
    });

    test('Exception types', () {
      expect(NoAudioReceivedException('test'), isA<EdgeTtsException>());
      expect(UnexpectedResponseException('test'), isA<EdgeTtsException>());
      expect(UnknownResponseException('test'), isA<EdgeTtsException>());
      expect(WebSocketException('test'), isA<EdgeTtsException>());
    });
  });
}
