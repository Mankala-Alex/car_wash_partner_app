import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_wash_partner/app/helpers/flutter_toast.dart';
import 'package:car_wash_partner/app/helpers/shared_preferences.dart';
import 'package:car_wash_partner/app/models/profile/all_services_model.dart';
import 'package:car_wash_partner/app/repositories/profile/profile_repostory.dart';

class AddServiceController extends GetxController {
  final ProfileRepository repository = ProfileRepository();

  final bool isEdit;
  final AllServicesModel? service;

  AddServiceController({required this.isEdit, this.service});

  final nameCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final priceCtrl = TextEditingController();

  /// Catalog service chosen in the dropdown (add mode only).
  String? selectedServiceId;

  var isLoading = false.obs;
  late String partnerId;

  @override
  void onInit() {
    super.onInit();
    loadPartnerId();

    // 🔥 PREFILL FOR EDIT
    if (isEdit && service != null) {
      nameCtrl.text = service!.serviceName;
      descCtrl.text = service!.description ?? "";
      priceCtrl.text = service!.price.toString();
    }
  }

  Future<void> loadPartnerId() async {
    partnerId = await SharedPrefsHelper.getString("partnerId");
  }

  Future<void> submitService() async {
    if (partnerId.isEmpty) {
      errorToast("failed_to_add_service".tr);
      return;
    }

    // Editing only touches the partner's price — the name and description are
    // owned by the admin catalog, not by the partner.
    final price = double.tryParse(priceCtrl.text.trim());
    if (price == null || price <= 0) {
      errorToast("price_must_be_positive".tr);
      return;
    }

    if (!isEdit && (selectedServiceId == null || selectedServiceId!.isEmpty)) {
      errorToast("please_select_a_service".tr);
      return;
    }

    final Map<String, dynamic> body = isEdit
        ? {"price": price}
        : {"service_id": selectedServiceId, "price": price};

    try {
      isLoading.value = true;

      if (isEdit) {
        await repository.editService(partnerId, service!.id, body);
      } else {
        await repository.addPartnerService(partnerId, body);
      }

      Get.back(result: true);
    } catch (e) {
      errorToast(_errorMessage(e));
    } finally {
      isLoading.value = false;
    }
  }

  String _errorMessage(dynamic error) {
    try {
      final data = error?.response?.data;
      if (data is Map && data['error'] != null) {
        return data['error'].toString();
      }
    } catch (_) {
      // fall through
    }
    return isEdit ? "failed_to_add_service".tr : "failed_to_add_service".tr;
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    descCtrl.dispose();
    priceCtrl.dispose();
    super.onClose();
  }
}
