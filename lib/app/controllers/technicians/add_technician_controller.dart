import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:dio/dio.dart';
import 'package:car_wash_partner/app/helpers/api_error_helper.dart';
import 'package:car_wash_partner/app/helpers/flutter_toast.dart';
import 'package:car_wash_partner/app/models/technician/technician_model.dart';
import 'package:car_wash_partner/app/repositories/technicians/technician_repository.dart';

/// Form used by a partner to add one of HIS technicians.
///
/// The technician is stored as PENDING: he cannot log in to the technician app
/// until the admin approves him from the admin portal.
class AddTechnicianController extends GetxController {
  final TechnicianRepository repository = TechnicianRepository();

  final firstNameCtrl = TextEditingController();
  final lastNameCtrl = TextEditingController();
  final designationCtrl = TextEditingController(text: "Technician");
  final mobileCtrl = TextEditingController();
  final userIdCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final confirmPasswordCtrl = TextEditingController();
  final cityCtrl = TextEditingController();
  final addressCtrl = TextEditingController();

  var areas = <AssignableArea>[].obs;
  var selectedAreaIds = <String>[].obs;
  var isLoadingAreas = false.obs;
  var isSubmitting = false.obs;
  var obscurePassword = true.obs;
  var errors = <String, String>{}.obs;

  bool get isArabic => Get.locale?.languageCode == 'ar';

  @override
  void onInit() {
    super.onInit();
    loadAreas();
  }

  Future<void> loadAreas() async {
    try {
      isLoadingAreas.value = true;

      final response = await repository.getServiceAreas();
      final data = response.data is Map ? response.data as Map : {};

      // ONLY the map zones (`service_zones`) the admin draws in the portal's
      // "Service Areas" page.
      //
      // `GET /api/partner/service-areas` also returns the legacy pincode table
      // (`areas` -> `service_areas`). Merging both is what put ~18 chips here
      // for the 6 real zones: the legacy table is a long list of old
      // city/pincode rows (Uppal, Tarnaka, Secunderabad, Qurtubah, ...) that
      // dispatch never uses.
      //
      // Dispatch is zone-first anyway: `technicianDispatchService` builds the
      // pool from `employee_service_zones`, and `employee_service_areas` is only
      // accepted so technicians assigned before zones existed keep working. So
      // the zones are the only choice that actually decides which bookings this
      // technician receives.
      final zones = (data['zones'] as List?) ?? const [];

      areas.value = zones
          .map((z) => AssignableArea.fromZoneJson(Map<String, dynamic>.from(z)))
          .toList();
    } on DioException catch (e) {
      errorToast(apiErrorMessage(e, "failed_to_load_service_areas".tr));
    } catch (_) {
      errorToast("failed_to_load_service_areas".tr);
    } finally {
      isLoadingAreas.value = false;
    }
  }

  void toggleArea(String areaId) {
    if (selectedAreaIds.contains(areaId)) {
      selectedAreaIds.remove(areaId);
    } else {
      selectedAreaIds.add(areaId);
    }
    errors.remove('serviceAreas');
  }

  /// Normalises "0501234567" / "+966..." / "501234567" to 9 local digits.
  String _localMobile(String raw) {
    var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('00')) digits = digits.substring(2);
    if (digits.startsWith('966')) digits = digits.substring(3);
    digits = digits.replaceFirst(RegExp(r'^0+'), '');
    return digits;
  }

  Map<String, String> _validate() {
    final next = <String, String>{};

    if (firstNameCtrl.text.trim().isEmpty) {
      next['firstName'] = "first_name_required".tr;
    }
    if (lastNameCtrl.text.trim().isEmpty) {
      next['lastName'] = "last_name_required".tr;
    }
    if (designationCtrl.text.trim().isEmpty) {
      next['designation'] = "designation_required".tr;
    }

    final mobile = _localMobile(mobileCtrl.text);
    if (mobile.isEmpty) {
      next['mobile'] = "mobile_number_required".tr;
    } else if (!RegExp(r'^5\d{8}$').hasMatch(mobile)) {
      next['mobile'] = "invalid_mobile_number".tr;
    }

    // The technician logs in to the technician app with this User ID + password
    // (the admin portal asks for the same pair).
    final userId = userIdCtrl.text.trim();
    if (userId.isEmpty) {
      next['userId'] = "user_id_required".tr;
    } else if (!RegExp(r'^[A-Za-z0-9._@-]{3,50}$').hasMatch(userId)) {
      next['userId'] = "invalid_user_id".tr;
    }

    if (passwordCtrl.text.trim().length < 6) {
      next['password'] = "password_min_6".tr;
    } else if (passwordCtrl.text != confirmPasswordCtrl.text) {
      next['confirmPassword'] = "passwords_do_not_match".tr;
    }

    if (selectedAreaIds.isEmpty) {
      next['serviceAreas'] = "select_at_least_one_area".tr;
    }

    return next;
  }

  Future<bool> submit() async {
    errors.value = _validate();
    if (errors.isNotEmpty) return false;

    try {
      isSubmitting.value = true;

      final zoneIds = <String>[];
      final areaIds = <String>[];
      for (final id in selectedAreaIds) {
        AssignableArea? match;
        for (final area in areas) {
          if (area.id == id) {
            match = area;
            break;
          }
        }
        if (match == null) continue;
        if (match.isZone) {
          zoneIds.add(id);
        } else {
          areaIds.add(id);
        }
      }

      await repository.createTechnician({
        "firstName": firstNameCtrl.text.trim(),
        "lastName": lastNameCtrl.text.trim(),
        "designation": designationCtrl.text.trim(),
        "contactNumber": _localMobile(mobileCtrl.text),
        "userId": userIdCtrl.text.trim(),
        "password": passwordCtrl.text,
        "city": cityCtrl.text.trim(),
        "address": addressCtrl.text.trim(),
        "serviceZoneIds": zoneIds,
        "serviceAreaIds": areaIds,
      });

      successToast("technician_added_waiting_approval".tr);
      return true;
    } on DioException catch (e) {
      final serverErrors = e.response?.data is Map
          ? (e.response!.data as Map)['errors']
          : null;
      if (serverErrors is Map && serverErrors.isNotEmpty) {
        // The API answers with field names (contactNumber, serviceZoneIds...);
        // map them to the keys this form uses so the error shows on the field.
        final mapped = <String, String>{};
        serverErrors.forEach((key, value) {
          final rawKey = key.toString();
          final fieldKey = rawKey == 'contactNumber'
              ? 'mobile'
              : (rawKey == 'serviceZoneIds' || rawKey == 'serviceAreaIds')
              ? 'serviceAreas'
              : rawKey;
          mapped[fieldKey] = value.toString();
        });
        errors.value = mapped;
      }
      errorToast(apiErrorMessage(e, "failed_to_add_technician".tr));
      return false;
    } catch (_) {
      errorToast("failed_to_add_technician".tr);
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    firstNameCtrl.dispose();
    lastNameCtrl.dispose();
    designationCtrl.dispose();
    mobileCtrl.dispose();
    userIdCtrl.dispose();
    passwordCtrl.dispose();
    confirmPasswordCtrl.dispose();
    cityCtrl.dispose();
    addressCtrl.dispose();
    super.onClose();
  }
}
