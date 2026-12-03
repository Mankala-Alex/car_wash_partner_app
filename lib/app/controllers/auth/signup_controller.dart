import 'package:car_wash_partner/app/helpers/flutter_toast.dart';
import 'package:car_wash_partner/app/helpers/loading_time.dart';
import 'package:car_wash_partner/app/models/location/map_location.dart';
import 'package:car_wash_partner/app/repositories/auth/auth_repository.dart';
import 'package:car_wash_partner/app/routes/app_routes.dart';
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SignupController extends GetxController {
  final AuthRepository repository = AuthRepository();

  // =========================================================
  // TEXT CONTROLLERS
  // =========================================================

  final companyNameController = TextEditingController();
  final ownerNameController = TextEditingController();

  final phoneNumberController = TextEditingController();

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // Current Location
  final latitudeController = TextEditingController();
  final longitudeController = TextEditingController();

  // =========================================================
  // OBSERVABLES
  // =========================================================

  final isLoading = false.obs;

  final isPasswordHidden = true.obs;
  final isConfirmPasswordHidden = true.obs;
  // Location selection state
  final isLocationSelected = false.obs;

  /// Address of the location picked on the map (empty until one is chosen).
  final selectedAddress = ''.obs;

  // =========================================================
  // REGISTER PARTNER
  // =========================================================

  Future<void> registerPartner() async {
    if (!_validateFields()) {
      return;
    }

    isLoading.value = true;
    final stopwatch = Stopwatch()..start();

    try {
      final requestBody = {
        "company_name": companyNameController.text.trim(),
        "owner_name": ownerNameController.text.trim(),
        "phone_number": phoneNumberController.text.trim(),
        "username": usernameController.text.trim(),
        "password": passwordController.text,

        // Current location (picked on the map)
        "latitude": _parseDouble(latitudeController.text),
        "longitude": _parseDouble(longitudeController.text),
      };

      debugPrint("========== REGISTRATION REQUEST ==========");
      debugPrint("$requestBody");
      debugPrint("==========================================");

      final response = await repository.postapipartnerregister(requestBody);

      debugPrint("========== REGISTRATION RESPONSE ==========");
      debugPrint("${response.data}");
      debugPrint("===========================================");

      if (response.data != null && response.data["success"] == true) {
        final partner = response.data["partner"];

        final partnerId = partner?["id"];
        final partnerCode = partner?["partner_code"];
        final status = partner?["status"];

        debugPrint("Registration successful");
        debugPrint("Partner ID: $partnerId");
        debugPrint("Partner Code: $partnerCode");
        debugPrint("Status: $status");

        // Save FCM token for the pending partner (non-blocking for navigation)
        try {
          debugPrint(
            'Attempting to obtain FCM token for partnerId: $partnerId',
          );
          final fcmToken = await FirebaseMessaging.instance.getToken();
          debugPrint('Obtained FCM token: $fcmToken');

          if (fcmToken != null && partnerId != null) {
            final resp = await repository.savePendingPartnerFcmToken(
              partnerId.toString(),
              fcmToken,
            );

            debugPrint(
              'savePendingPartnerFcmToken response status: ${resp.statusCode}',
            );
            debugPrint(
              'savePendingPartnerFcmToken response data: ${resp.data}',
            );
            debugPrint('Pending partner FCM token saved');
          } else {
            debugPrint(
              'No FCM token available or missing partnerId; skipping save.',
            );
          }
        } catch (e, st) {
          debugPrint('FCM token save error: $e');
          debugPrint('$st');
        }

        // Navigate to pending screen — keep the loader up for at least 2 s so
        // the registration screen (dimmed) stays visible instead of a blank
        // white screen.
        await awaitMinimumLoaderTime(stopwatch);

        Get.toNamed(
          Routes.registrationPending,
          arguments: {
            "partner_id": partnerId,
            "partner_code": partnerCode,
            "status": status,
          },
        );
      } else {
        errorToast(
          response.data?["message"] ??
              response.data?["error"] ??
              "Registration failed",
        );
      }
    } on DioException catch (e) {
      debugPrint("========== REGISTRATION ERROR ==========");
      debugPrint("Status Code: ${e.response?.statusCode}");
      debugPrint("Response Data: ${e.response?.data}");
      debugPrint("Request URL: ${e.requestOptions.uri}");
      debugPrint("Request Data: ${e.requestOptions.data}");
      debugPrint("=========================================");

      errorToast(
        e.response?.data?["message"]?.toString() ??
            e.response?.data?["error"]?.toString() ??
            "Registration failed",
      );
    } catch (e) {
      debugPrint("Unexpected registration error: $e");

      errorToast("Unable to complete registration.");
    } finally {
      isLoading.value = false;
    }
  }

  // =========================================================
  // VALIDATION
  // =========================================================

  bool _validateFields() {
    if (companyNameController.text.trim().isEmpty) {
      _showError("Please enter company name");
      return false;
    }

    if (ownerNameController.text.trim().isEmpty) {
      _showError("Please enter owner name");
      return false;
    }

    if (phoneNumberController.text.trim().isEmpty) {
      _showError("Please enter phone number");
      return false;
    }

    if (usernameController.text.trim().isEmpty) {
      _showError("Please enter username");
      return false;
    }

    if (passwordController.text.isEmpty) {
      _showError("Please enter password");
      return false;
    }

    if (confirmPasswordController.text.isEmpty) {
      _showError("Please confirm password");
      return false;
    }

    if (passwordController.text != confirmPasswordController.text) {
      _showError("Passwords do not match");
      return false;
    }

    // Location must be selected
    if (latitudeController.text.trim().isEmpty ||
        longitudeController.text.trim().isEmpty) {
      _showError("please_add_location".tr);
      return false;
    }

    if (double.tryParse(latitudeController.text.trim()) == null) {
      _showError("Invalid latitude");
      return false;
    }

    if (double.tryParse(longitudeController.text.trim()) == null) {
      _showError("Invalid longitude");
      return false;
    }

    return true;
  }

  // =========================================================
  // ADD LOCATION (map picker)
  // =========================================================

  /// Opens the full-screen map so the partner can pick *any* location
  /// (search by address, tap on the map or jump to the current position).
  Future<void> pickLocationOnMap() async {
    // NOTE: the generic parameter has to stay `dynamic` — GetX builds a
    // `GetPageRoute<dynamic>` and `toNamed<MapLocation>` would throw a cast
    // error (`GetPageRoute<dynamic>` is not a `Route<MapLocation?>`).
    final result = await Get.toNamed<dynamic>(
      Routes.pickLocation,
      arguments: {
        'latitude': _parseDouble(latitudeController.text),
        'longitude': _parseDouble(longitudeController.text),
      },
    );

    if (result is! MapLocation) return;

    applyPickedLocation(result);
  }

  /// Stores the location returned by the map picker.
  void applyPickedLocation(MapLocation location) {
    latitudeController.text = location.latitude.toString();
    longitudeController.text = location.longitude.toString();
    selectedAddress.value = location.address;
    isLocationSelected.value = true;

    successToast('location_added_successfully'.tr);
  }

  // =========================================================
  // PARSE DOUBLE
  // =========================================================

  double? _parseDouble(String value) {
    if (value.trim().isEmpty) {
      return null;
    }

    return double.tryParse(value.trim());
  }

  // =========================================================
  // ERROR
  // =========================================================

  void _showError(String message) {
    errorToast(message);
  }

  // =========================================================
  // DISPOSE
  // =========================================================

  @override
  void onClose() {
    companyNameController.dispose();
    ownerNameController.dispose();

    phoneNumberController.dispose();

    usernameController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    latitudeController.dispose();
    longitudeController.dispose();

    super.onClose();
  }
}
