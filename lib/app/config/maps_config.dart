import 'package:flutter/foundation.dart';

/// Google Maps Platform credentials.
///
/// Project: `washgate4carwash-3500710`.
///
/// The Android key is restricted to the Android app (package + SHA-1) and the
/// iOS key to the iOS bundle id, so the key that is used at runtime has to
/// match the platform. The same key is also used for the Places / Geocoding
/// web-service calls made by the location picker.
class MapsConfig {
  const MapsConfig._();

  /// `Maps Platform API Key - Android`
  static const String androidApiKey = 'AIzaSyANAQJobBddB0gkR2WJ2IanNnKaEK8Ee48';

  /// `Maps Platform API Key - iOS`
  static const String iosApiKey = 'AIzaSyDbyatsE6Lg2VDHTHTKkLc8uhPPPy6U9t8';

  /// Key for the platform the app is currently running on.
  static String get apiKey =>
      defaultTargetPlatform == TargetPlatform.iOS ? iosApiKey : androidApiKey;
}
