/// DRM module is used to handle DRM operations with clock skew correction.
/// Currently the only DRM operation is generating the Sec-MS-GEC token value
/// used in all API requests to Microsoft Edge's online text-to-speech service.
library edge_dart.drm;

import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'constants.dart';
import 'exceptions.dart';

/// Windows file time epoch (1601-01-01 00:00:00 UTC) in Unix timestamp
const int winEpoch = 11644473600;

/// Seconds to nanoseconds conversion factor
const double sToNs = 1e9;

/// Class to handle DRM operations with clock skew correction.
class DRM {
  /// Clock skew in seconds for time adjustment
  static double clockSkewSeconds = 0.0;

  /// Adjust the clock skew in seconds in case the system clock is off.
  /// 
  /// This method updates the [clockSkewSeconds] attribute of the DRM class
  /// to the specified number of seconds.
  /// 
  /// [skewSeconds]: The number of seconds to adjust the clock skew to.
  static void adjClockSkewSeconds(double skewSeconds) {
    clockSkewSeconds += skewSeconds;
  }

  /// Gets the current timestamp in Unix format with clock skew correction.
  /// 
  /// Returns: The current timestamp in Unix format with clock skew correction.
  static double getUnixTimestamp() {
    return DateTime.now().millisecondsSinceEpoch / 1000.0 + clockSkewSeconds;
  }

  /// Parses an RFC 2616 date string into a Unix timestamp.
  /// 
  /// This function parses an RFC 2616 date string into a Unix timestamp.
  /// 
  /// [date]: RFC 2616 date string to parse.
  /// 
  /// Returns: Unix timestamp of the parsed date string, or null if parsing failed.
  static double? parseRfc2616Date(String date) {
    try {
      // Parse RFC 2616 date format: "Thu, 01 Jan 1970 00:00:00 GMT"
      // First try to parse as-is
      try {
        final dateTime = DateTime.parse(date);
        return dateTime.millisecondsSinceEpoch / 1000.0;
      } catch (_) {
        // If that fails, try to convert format
        // Convert from "Thu, 01 Jan 1970 00:00:00 GMT" to ISO format
        final parts = date.split(' ');
        if (parts.length >= 5) {
          final day = parts[1];
          final month = parts[2];
          final year = parts[3];
          final time = parts[4];
          
          // Month mapping
          const months = {
            'Jan': '01', 'Feb': '02', 'Mar': '03', 'Apr': '04',
            'May': '05', 'Jun': '06', 'Jul': '07', 'Aug': '08',
            'Sep': '09', 'Oct': '10', 'Nov': '11', 'Dec': '12',
          };
          
          final monthNum = months[month];
          if (monthNum != null) {
            final isoDate = '$year-$monthNum-${day.padLeft(2, '0')}T${time}Z';
            final dateTime = DateTime.parse(isoDate);
            return dateTime.millisecondsSinceEpoch / 1000.0;
          }
        }
      }
    } catch (e) {
      // Return null on any parsing error
    }
    return null;
  }

  /// Handle a client response error.
  /// 
  /// This method adjusts the clock skew based on the server date in the response headers
  /// and throws a SkewAdjustmentError if the server date is missing or invalid.
  /// 
  /// [response]: The HTTP response to handle.
  static void handleClientResponseError(http.Response response) {
    final serverDate = response.headers['date'];
    
    if (serverDate == null) {
      throw SkewAdjustmentError('No server date in headers.');
    }
    
    final serverDateParsed = parseRfc2616Date(serverDate);
    if (serverDateParsed == null) {
      throw SkewAdjustmentError('Failed to parse server date: $serverDate');
    }
    
    final clientDate = getUnixTimestamp();
    adjClockSkewSeconds(serverDateParsed - clientDate);
  }

  /// Generates the Sec-MS-GEC token value.
  /// 
  /// This function generates a token value based on the current time in Windows file time format
  /// adjusted for clock skew, and rounded down to the nearest 5 minutes. The token is then hashed
  /// using SHA256 and returned as an uppercased hex digest.
  /// 
  /// Returns: The generated Sec-MS-GEC token value.
  /// 
  /// See Also: https://github.com/rany2/edge-tts/issues/290#issuecomment-2464956570
  static String generateSecMsGec() {
    // Get the current timestamp in Unix format with clock skew correction
    double ticks = getUnixTimestamp();

    // Switch to Windows file time epoch (1601-01-01 00:00:00 UTC)
    ticks += winEpoch;

    // Round down to the nearest 5 minutes (300 seconds)
    ticks -= ticks % 300;

    // Convert the ticks to 100-nanosecond intervals (Windows file time format)
    ticks *= sToNs / 100;

    // Create the string to hash by concatenating the ticks and the trusted client token
    final strToHash = '${ticks.round()}$trustedClientToken';

    // Compute the SHA256 hash and return the uppercased hex digest
    final bytes = utf8.encode(strToHash);
    final digest = sha256.convert(bytes);
    return digest.toString().toUpperCase();
  }
}
