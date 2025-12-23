import 'package:flutter/foundation.dart';

/// Lightweight platform helper used across the app.
class PlatformUtils {
  /// True when running on web.
  static bool get isWeb => kIsWeb;

  /// True when running on a mobile platform (Android/iOS).
  static bool get isMobile =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  /// True when running on desktop (macOS/Windows/Linux).
  static bool get isDesktop =>
      !kIsWeb && (defaultTargetPlatform == TargetPlatform.macOS || defaultTargetPlatform == TargetPlatform.windows || defaultTargetPlatform == TargetPlatform.linux);
}