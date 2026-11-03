import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_wash_partner/app/helpers/api_error_helper.dart';
import 'package:car_wash_partner/app/helpers/flutter_toast.dart';
import 'package:car_wash_partner/app/helpers/secure_store.dart';
import 'package:car_wash_partner/app/helpers/shared_preferences.dart';
import 'package:car_wash_partner/app/repositories/auth/auth_repository.dart';
import 'package:car_wash_partner/app/routes/app_routes.dart';

/// Controller for the partner "Delete Account" screen.
///
/// The backend (`DELETE /api/partners/me`) identifies the partner from the JWT,
/// so the app only sends the confirmation word it made the user type.
class DeleteAccountController extends GetxController {
  final AuthRepository repository = AuthRepository();

  /// The user has to type this exact word before the button unlocks.
  static const String confirmationWord = 'DELETE';

  final TextEditingController confirmController = TextEditingController();

  final isLoading = false.obs;

  /// True only when the typed text matches [confirmationWord].
  final canDelete = false.obs;

  @override
  void onInit() {
    super.onInit();
    confirmController.addListener(_syncCanDelete);
  }

  @override
  void onClose() {
    confirmController.removeListener(_syncCanDelete);
    confirmController.dispose();
    super.onClose();
  }

  void _syncCanDelete() {
    canDelete.value =
        !isLoading.value && confirmController.text.trim() == confirmationWord;
  }

  /// Calls the backend and, on success, clears every trace of the session.
  Future<void> deleteAccount() async {
    if (isLoading.value) return;

    final typed = confirmController.text.trim();

    if (typed != confirmationWord) {
      errorToast('delete_account_confirm_mismatch'.tr);
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();

    isLoading.value = true;
    _syncCanDelete();

    try {
      await repository.deletePartnerAccount(confirmation: typed);

      await _clearLocalData();

      successToast('account_deleted_successfully'.tr);

      Get.deleteAll(force: true);
      Get.offAllNamed(Routes.login);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final data = e.response?.data;
      final code = data is Map ? data['code'] : null;

      if (status == 409 || code == 'ACTIVE_BOOKINGS') {
        // Show the message the backend returned for active jobs.
        _showBlockedDialog(apiErrorMessage(e, 'active_job_exists'.tr));
      } else {
        errorToast(apiErrorMessage(e, 'unable_to_delete_account'.tr));
      }
    } catch (e) {
      errorToast('unable_to_delete_account'.tr);
    } finally {
      isLoading.value = false;
      _syncCanDelete();
    }
  }

  void _showBlockedDialog(String message) {
    Get.dialog(
      AlertDialog(
        title: Text('active_job_exists'.tr),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text('cancel'.tr)),
        ],
      ),
      barrierDismissible: true,
    );
  }

  /// Clear the JWT (secure storage) and every cached partner value.
  Future<void> _clearLocalData() async {
    try {
      await FlutterSecureStore().deleteAllData();
    } catch (e) {
      print('⚠️ Secure storage clear error during account deletion: $e');
    }

    try {
      await SharedPrefsHelper.clearAll();
    } catch (e) {
      print('⚠️ SharedPreferences clear error during account deletion: $e');
    }
  }
}
