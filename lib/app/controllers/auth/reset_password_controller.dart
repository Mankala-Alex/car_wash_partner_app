import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:car_wash_partner/app/helpers/flutter_toast.dart';
import 'package:car_wash_partner/app/helpers/shared_preferences.dart';
import 'package:car_wash_partner/app/helpers/api_error_helper.dart';
import 'package:car_wash_partner/app/models/auth/forgot_password_model.dart';
import 'package:car_wash_partner/app/repositories/auth/forgot_password_repository.dart';
import 'package:car_wash_partner/app/routes/app_routes.dart';

/// Step 3 of the partner forgot-password flow: sets the new password with the
/// `reset_token` returned by verify-otp (valid for 15 minutes by default).
class ResetPasswordController extends GetxController {
  final ForgotPasswordRepository repository = ForgotPasswordRepository();

  final newPasswordCtrl = TextEditingController();
  final confirmPasswordCtrl = TextEditingController();

  late final String resetToken;
  late final String maskedMobile;

  final isLoading = false.obs;
  final showNew = false.obs;
  final showConfirm = false.obs;

  /// Password policy (same as partners/change-password on the backend):
  /// at least 6 characters and must include letters and numbers.
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 72;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    resetToken = (args['reset_token'] ?? '').toString();
    maskedMobile = (args['masked_mobile'] ?? '').toString();
  }

  // ================= VALIDATION =================
  bool validate() {
    final newPassword = newPasswordCtrl.text.trim();
    final confirmPassword = confirmPasswordCtrl.text.trim();

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      errorToast("all_fields_are_required".tr);
      return false;
    }

    if (newPassword.length < minPasswordLength ||
        newPassword.length > maxPasswordLength) {
      errorToast("password_policy_hint".tr);
      return false;
    }

    if (!RegExp(r'[A-Za-z]').hasMatch(newPassword) ||
        !RegExp(r'\d').hasMatch(newPassword)) {
      errorToast("password_policy_hint".tr);
      return false;
    }

    if (newPassword != confirmPassword) {
      errorToast("passwords_do_not_match".tr);
      return false;
    }

    return true;
  }

  // ================= RESET PASSWORD =================
  Future<void> resetPassword() async {
    if (isLoading.value || !validate()) return;

    if (resetToken.isEmpty) {
      errorToast("something_went_wrong".tr);
      return;
    }

    isLoading.value = true;

    try {
      final response = await repository.resetPassword(
        resetToken: resetToken,
        newPassword: newPasswordCtrl.text.trim(),
        confirmPassword: confirmPasswordCtrl.text.trim(),
      );

      final result = ResetPasswordModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );

      if (result.success) {
        successToast(result.message);

        newPasswordCtrl.clear();
        confirmPasswordCtrl.clear();

        // New password is active – send the partner back to login with the
        // username already filled in.
        final username = result.loginIdentifier.isNotEmpty
            ? result.loginIdentifier
            : (result.partner?.username ?? '');

        if (username.isNotEmpty) {
          await SharedPrefsHelper.setString(
            SharedPrefsHelper.forgotPasswordUsername,
            username,
          );
        }

        Get.offAllNamed(Routes.login);
      } else {
        errorToast(
          result.message.isNotEmpty
              ? result.message
              : "something_went_wrong".tr,
        );
      }
    } on DioException catch (e) {
      // 400 / 401 / 410 – expired or invalid reset token, weak password, ...
      errorToast(apiErrorMessage(e, "something_went_wrong".tr));
    } catch (e) {
      errorToast("something_went_wrong".tr);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    newPasswordCtrl.dispose();
    confirmPasswordCtrl.dispose();
    super.onClose();
  }
}
