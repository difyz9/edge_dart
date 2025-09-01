/// Voice management functionality for edge_dart package.

import 'dart:convert';
import 'package:http/http.dart' as http;

import 'constants.dart';
import 'drm.dart';
import 'models.dart';
import 'exceptions.dart';

/// Manages available voices and provides voice discovery functionality
class VoicesManager {
  List<Voice> _voices = [];
  bool _initialized = false;

  VoicesManager._();

  /// Creates and initializes a VoicesManager instance
  static Future<VoicesManager> create({List<Voice>? customVoices}) async {
    final manager = VoicesManager._();
    if (customVoices != null) {
      manager._voices = customVoices;
    } else {
      manager._voices = await listVoices();
    }
    manager._initialized = true;
    return manager;
  }

  /// Find voices matching the specified criteria
  List<Voice> find({
    String? gender,
    String? locale,
    String? language,
  }) {
    if (!_initialized) {
      throw StateError('VoicesManager not initialized. Call VoicesManager.create() first.');
    }

    return _voices.where((voice) {
      if (gender != null && voice.gender != gender) return false;
      if (locale != null && voice.locale != locale) return false;
      if (language != null && voice.language != language) return false;
      return true;
    }).toList();
  }

  /// Get all available voices
  List<Voice> get voices {
    if (!_initialized) {
      throw StateError('VoicesManager not initialized. Call VoicesManager.create() first.');
    }
    return List.unmodifiable(_voices);
  }
}

/// List all available voices from Microsoft Edge TTS service
Future<List<Voice>> listVoices({
  http.Client? client,
  String? proxy,
}) async {
  final httpClient = client ?? http.Client();
  
  try {
    return await _listVoicesInternal(httpClient);
  } catch (e) {
    if (e is UnexpectedResponseException && e.message.contains('403')) {
      // Handle 403 error with DRM retry mechanism
      try {
        // In a real implementation, we'd need the response headers
        // For now, just try once more with a fresh token
        return await _listVoicesInternal(httpClient);
      } catch (retryError) {
        rethrow;
      }
    } else {
      rethrow;
    }
  } finally {
    if (client == null) {
      httpClient.close();
    }
  }
}

/// Internal method to list voices
Future<List<Voice>> _listVoicesInternal(http.Client httpClient) async {
  try {
    final uri = Uri.parse('$voiceListUrl&Sec-MS-GEC=${DRM.generateSecMsGec()}&Sec-MS-GEC-Version=$secMsGecVersion');
    
    final response = await httpClient.get(
      uri,
      headers: Map<String, String>.from(voiceHeaders),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);
      return data.map((voiceData) {
        // Ensure VoiceTag exists and has required fields
        if (voiceData['VoiceTag'] == null) {
          voiceData['VoiceTag'] = <String, dynamic>{};
        }
        
        final voiceTag = voiceData['VoiceTag'] as Map<String, dynamic>;
        if (voiceTag['ContentCategories'] == null) {
          voiceTag['ContentCategories'] = <String>[];
        }
        if (voiceTag['VoicePersonalities'] == null) {
          voiceTag['VoicePersonalities'] = <String>[];
        }
        
        return Voice.fromJson(voiceData as Map<String, dynamic>);
      }).toList();
    } else if (response.statusCode == 403) {
      // Handle DRM-related issues like in the Python version
      if (response.headers['date'] != null) {
        DRM.handleClientResponseError(response);
      }
      throw UnexpectedResponseException('Access forbidden. Status: ${response.statusCode}');
    } else {
      throw UnexpectedResponseException('Failed to fetch voices. Status: ${response.statusCode}');
    }
  } catch (e) {
    if (e is EdgeTtsException) rethrow;
    throw UnexpectedResponseException('Failed to fetch voices: $e');
  }
}

/// Print available voices in a formatted table
void printVoices(List<Voice> voices) {
  final sortedVoices = voices.toList()
    ..sort((a, b) => a.shortName.compareTo(b.shortName));

  print('Name'.padRight(35) +
        'Gender'.padRight(10) +
        'ContentCategories'.padRight(25) +
        'VoicePersonalities');
  print('-' * 100);

  for (final voice in sortedVoices) {
    final contentCategories = voice.voiceTag.contentCategories.join(', ');
    final voicePersonalities = voice.voiceTag.voicePersonalities.join(', ');
    
    print('${voice.shortName.padRight(35)}'
          '${voice.gender.padRight(10)}'
          '${contentCategories.padRight(25)}'
          '$voicePersonalities');
  }
}
