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

class SplashScreenController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    startTimer();
  }

  Future<void> startTimer() async {
    await Future.delayed(const Duration(seconds: 2));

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
      Get.offNamed(Routes.dashboard);
      return;
    }

    // Not logged in: only ask for the language once, afterwards go to login.
    final languageCode = await SharedPrefsHelper.getString(
      SharedPrefsHelper.languageCode,
    );

    Get.offNamed(languageCode.isEmpty ? Routes.langeSelection : Routes.login);
  }
}
