import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:car_wash_partner/app/helpers/flutter_toast.dart';
import 'package:car_wash_partner/app/helpers/loading_time.dart';
import 'package:car_wash_partner/app/helpers/partner_profile_prefs.dart';
import 'package:car_wash_partner/app/helpers/shared_preferences.dart';
import 'package:car_wash_partner/app/helpers/secure_store.dart';
import 'package:car_wash_partner/app/models/profile/partner_profile_model.dart';
import 'package:car_wash_partner/app/repositories/auth/auth_repository.dart';
import 'package:car_wash_partner/app/routes/app_routes.dart';

class LoginController extends GetxController {
  final AuthRepository _repo = AuthRepository();

  // ✅ REQUIRED
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  var isPasswordHidden = true.obs;
  var isLoading = false.obs;

  /// Message shown under the login fields (e.g. wrong credentials).
  var loginError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _prefillUsernameAfterReset();
  }

  /// The forgot-password flow stores the username before sending the partner
  /// back here, so the field is already filled in after a reset.
  Future<void> _prefillUsernameAfterReset() async {
    try {
      final username = await SharedPrefsHelper.getString(
        SharedPrefsHelper.forgotPasswordUsername,
      );

      if (username.isEmpty) return;

      usernameController.text = username;
      passwordController.clear();

      await SharedPrefsHelper.remove(SharedPrefsHelper.forgotPasswordUsername);
    } catch (e) {
      debugPrint('Username prefill failed: $e');
    }
  }

  void clearError() {
    if (loginError.value.isNotEmpty) loginError.value = '';
  }

  Future<void> loginPartner() async {
    if (isLoading.value) return;

    loginError.value = '';

    final username = usernameController.text.trim();
    final password = passwordController.text.trim();

    if (username.isEmpty) {
      _showError("user_id_is_required".tr);
      return;
    }

    if (password.isEmpty) {
      _showError("password_is_required".tr);
      return;
    }

    isLoading.value = true;
    final stopwatch = Stopwatch()..start();
    try {
      final response = await _repo.postapipartnerlogin({
        "username": username,
        "password": password,
      });

      final data = response?.data;

      if (response == null) {
        // Offline — the no-internet dialog is already displayed by ApiService.
        return;
      }

      if (data is Map && data["success"] == true) {
        final partner = data["partner"];
        final token = data["token"];

        if (partner is Map) {
          final profile = PartnerProfileModel.fromJson(
            Map<String, dynamic>.from(partner),
          );

          // Cache the profile so the profile screens render instantly.
          await PartnerProfilePrefs.save(profile);
          await SharedPrefsHelper.setString("partnerId", profile.id);
        } else {
          await SharedPrefsHelper.setString("partnerId", "");
        }

        await FlutterSecureStore().storeSingleValue(
          SharedPrefsHelper.accessToken,
          token,
        );

        await registerFcmToken();

        // Keep the loader on this screen for at least 2 s before navigating.
        await awaitMinimumLoaderTime(stopwatch);

        Get.offAllNamed(Routes.dashboard);
        return;
      }

      // API replied but login was not successful -> show the message
      _showError(_errorFor(data));
    } on DioException catch (e) {
      final data = e.response?.data;

      // Admin switched this partner's app login off.
      if (data is Map && data["code"] == "ACCOUNT_DEACTIVATED") {
        _showError("account_deactivated_contact_admin".tr);
        return;
      }

      _showError(_errorFor(data));
    } catch (e) {
      debugPrint('Login failed: $e');
      _showError("somthing_wrng_try_again".tr);
    } finally {
      isLoading.value = false;
    }
  }

  void _showError(String message) {
    loginError.value = message;
    errorToast(message);
  }

  /// Deactivated / rejected accounts get a localised message; everything else
  /// falls back to the message returned by the API.
  String _errorFor(dynamic data) {
    if (data is Map) {
      final code = data["code"];
      if (code == "ACCOUNT_DEACTIVATED") {
        return "account_deactivated_contact_admin".tr;
      }
    }

    return _extractError(data);
  }

  /// Reads a human readable message from whatever the API returned
  /// (Map / String / ASP.NET validation errors).
  String _extractError(dynamic data) {
    if (data is Map) {
      for (final key in const ['error', 'message', 'detail', 'title']) {
        final value = data[key];
        if (value is String && value.trim().isNotEmpty) {
          return value.trim();
        }
      }

      final errors = data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) return first.first.toString();
        if (first is String && first.trim().isNotEmpty) return first.trim();
      }
    } else if (data is String && data.trim().isNotEmpty) {
      return data.trim();
    }

    return "invalid_credentials".tr;
  }

  // @override
  // void onClose() {
  //   usernameController.dispose();
  //   passwordController.dispose();
  //   super.onClose();
  // }

  Future<void> registerFcmToken() async {
    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();

      if (fcmToken == null || fcmToken.isEmpty) {
        debugPrint('FCM token is null');
        return;
      }

      await _repo.registerPartnerFcmToken({"fcmToken": fcmToken});

      debugPrint('Partner FCM token registered');
    } catch (e) {
      debugPrint('FCM token registration failed: $e');
    }
  }
}
