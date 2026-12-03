// // my_new_app/lib/app/controllers/splash_screen_controller.dart
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../routes/app_routes.dart';

// class SplashScreenController extends GetxController {
//   Future<void> startTimer(BuildContext context) async {
//     await Future.delayed(const Duration(seconds: 2)); // Reduced for demo

//     // API-related checks (commented out until needed)
//     /*
//     bool isViewed = await SharedPrefsHelper.getBool(
//       SharedPrefsHelper.isLanguageSet,
//     );
//     String? accessToken = await FlutterSecureStore().getSingleValue(
//       SharedPrefsHelper.accessToken,
//     );
//     if (accessToken != null && accessToken != "") {
//       Get.offNamed(Routes.dashboard);
//     } else if (isViewed) {
//       Get.offNamed(Routes.login);
//     } else {
//       Get.offNamed(Routes.langeSelection);
//     }
//     */

//     // Navigate to language selection for template
//     Get.offNamed(Routes.login);
//   }
// }

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import '../helpers/secure_store.dart';
import '../helpers/shared_preferences.dart';
import '../routes/app_routes.dart';

/// Drives the splash screen.
///
/// There is deliberately **no fixed delay** here: the splash stays visible for
/// exactly as long as `assets/animations/washgate-splash.json` takes to play
/// (it is a Lottie file, so its duration lives inside the JSON and is read by
/// the view once the composition is loaded). The view calls
/// [onSplashAnimationComplete] on the last frame — only then do we navigate.
class SplashScreenController extends GetxController {
  /// Route resolved from the stored session. Started in [onInit] so the
  /// token/language lookups overlap with the animation instead of delaying it.
  Future<void>? _resolveTask;
  String? _resolvedRoute;

  /// Guards against double navigation (animation completion + error fallback).
  bool _hasNavigated = false;

  @override
  void onInit() {
    super.onInit();
    _resolveTask = _resolveNextRoute();
  }

  /// Called by the view once the splash animation has finished playing.
  Future<void> onSplashAnimationComplete() async {
    if (_hasNavigated) return;
    _hasNavigated = true;

    await _resolveTask;

    Get.offNamed(_resolvedRoute ?? Routes.login);
  }

  /// Fallback used when the animation cannot be loaded or played, so a broken
  /// asset never leaves the app stuck on the splash screen.
  Future<void> onSplashAnimationFailed() => onSplashAnimationComplete();

  Future<void> _resolveNextRoute() async {
    // 🔐 Keep the partner signed in across app restarts: the JWT is kept in
    // secure storage by LoginController, so if it is still there we can go
    // straight to the dashboard instead of asking for credentials again.
    String? accessToken;
    try {
      accessToken = await FlutterSecureStore().getSingleValue(
        SharedPrefsHelper.accessToken,
      );
    } catch (e) {
      // A corrupted keystore entry must not block the app on the splash.
      debugPrint('Splash: reading access token failed: $e');
    }

    if (accessToken != null && accessToken.trim().isNotEmpty) {
      _resolvedRoute = Routes.dashboard;
      return;
    }

    // Not logged in: only ask for the language once, afterwards go to login.
    String languageCode = '';
    try {
      languageCode = await SharedPrefsHelper.getString(
        SharedPrefsHelper.languageCode,
      );
    } catch (e) {
      debugPrint('Splash: reading language code failed: $e');
    }

    _resolvedRoute =
        languageCode.isEmpty ? Routes.langeSelection : Routes.login;
  }
}
