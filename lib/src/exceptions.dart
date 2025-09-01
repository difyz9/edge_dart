/// Exception classes for edge_dart package.

/// Base exception class for edge_dart
abstract class EdgeTtsException implements Exception {
  final String message;
  const EdgeTtsException(this.message);
  
  @override
  String toString() => 'EdgeTtsException: $message';
}

/// Exception thrown when no audio is received from the service
class NoAudioReceivedException extends EdgeTtsException {
  const NoAudioReceivedException(super.message);
  
  @override
  String toString() => 'NoAudioReceivedException: $message';
}

/// Exception thrown when an unexpected response is received
class UnexpectedResponseException extends EdgeTtsException {
  const UnexpectedResponseException(super.message);
  
  @override
  String toString() => 'UnexpectedResponseException: $message';
}

/// Exception thrown when an unknown response is received
class UnknownResponseException extends EdgeTtsException {
  const UnknownResponseException(super.message);
  
  @override
  String toString() => 'UnknownResponseException: $message';
}

/// Exception thrown when an error occurs with the WebSocket.
class WebSocketException extends EdgeTtsException {
  const WebSocketException(super.message);
  
  @override
  String toString() => 'WebSocketException: $message';
}

/// Exception thrown when an error occurs while adjusting the clock skew.
class SkewAdjustmentError extends EdgeTtsException {
  const SkewAdjustmentError(super.message);
  
  @override
  String toString() => 'SkewAdjustmentError: $message';
}
