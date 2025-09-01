import 'package:edge_dart/edge_dart.dart';

void main() async {
  try {
    print('Testing voice listing...');
    final voices = await listVoices();
    print('Found ${voices.length} voices');
    
    if (voices.isNotEmpty) {
      print('First voice: ${voices.first.shortName}');
      
      // Test with a very simple case
      print('Testing TTS...');
      final communicate = Communicate('Hello', voices.first.shortName);
      await communicate.save('test_output.mp3');
      print('TTS completed successfully!');
    }
  } catch (e) {
    print('Error: $e');
  }
}
