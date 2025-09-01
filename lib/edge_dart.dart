/// A Dart implementation of Microsoft Edge Text-to-Speech (TTS) API.
///
/// This library provides text-to-speech functionality using Microsoft Edge's
/// online TTS service, with DRM authentication, WebSocket streaming, and
/// real-time audio generation.
library edge_dart;

// Core classes
export 'src/communicate.dart';
export 'src/models.dart';
export 'src/voices.dart';
export 'src/exceptions.dart';
export 'src/sub_maker.dart';
export 'src/advanced_sub_maker.dart';
export 'src/constants.dart';
export 'src/drm.dart';
