import '../lib/src/drm.dart';

void main() {
  print('Testing DRM functionality...');
  
  // Test DRM token generation
  final token1 = DRM.generateSecMsGec();
  print('Generated DRM token: $token1');
  
  // Test timestamp functionality
  final timestamp = DRM.getUnixTimestamp();
  print('Current timestamp: $timestamp');
  
  // Test clock skew adjustment
  print('Initial clock skew: ${DRM.clockSkewSeconds}');
  DRM.adjClockSkewSeconds(5.0);
  print('After adjustment: ${DRM.clockSkewSeconds}');
  
  // Test date parsing
  final testDate = 'Thu, 01 Jan 1970 00:00:00 GMT';
  final parsed = DRM.parseRfc2616Date(testDate);
  print('Parsed date "$testDate": $parsed');
  
  // Generate another token to verify consistency
  final token2 = DRM.generateSecMsGec();
  print('Second DRM token: $token2');
  
  print('\nDRM functionality test completed successfully!');
}
