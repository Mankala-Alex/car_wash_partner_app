import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../custome_widgets/logout.dart';
import '../theme/app_theme.dart';

/// Handles the "the admin deactivated your account" flow in the partner app.
///
/// The backend answers every protected call from a deactivated partner with
/// `403 { code: "ACCOUNT_DEACTIVATED" }` (and the login endpoint returns the
/// same code). The Dio error interceptor in `api_service.dart` calls
/// [showDeactivatedDialog], which shows a blocking dialog — exactly like the
/// technician app — and signs the partner out when they tap OK.
class AccountDeactivationService {
  AccountDeactivationService._();

  /// Whether the dialog was already shown, so a burst of parallel API failures
  /// (dashboard loads several endpoints at once) cannot stack dialogs.
  static bool _shown = false;

  /// Guards against a double tap on the OK button.
  static bool _isLoggingOut = false;

  static bool get wasShown => _shown;

  /// Reset the state after the logout completed so the dialog can be shown
  /// again on the next login attempt.
  static void resetDeactivationState() {
    _shown = false;
    _isLoggingOut = false;
  }

  /// Show the deactivation dialog once. Tapping OK clears the session and
  /// navigates to the login screen (reuses the normal logout flow).
  static Future<void> showDeactivatedDialog({String? message}) async {
    if (_shown) return;
    _shown = true;

    final displayMessage = message ?? "account_deactivated_message".tr;

    debugPrint('[DEACT] showDeactivatedDialog: $displayMessage');

    // Show on the next frame so a dialog opened during splash / startup does
    // not fight the current navigation.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.dialog(
        PopScope(
          canPop: false,
          child: AlertDialog(
            title: Text("account_deactivated_title".tr),
            content: Text(displayMessage),
            actions: [
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () async {
                    if (_isLoggingOut) return;
                    _isLoggingOut = true;

                    try {
                      // Close the dialog first, then wipe the session.
                      if (Get.isDialogOpen == true) {
                        Get.back();
                      }

                      await logout();
                    } catch (e) {
                      debugPrint('[DEACT] Logout failed: $e');
                      _isLoggingOut = false;
                    } finally {
                      resetDeactivationState();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondaryLight,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    "ok".tr,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        barrierDismissible: false,
      );
    });
  }
}
