import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_wash_partner/app/controllers/technicians/add_technician_controller.dart';
import 'package:car_wash_partner/app/models/technician/technician_model.dart';
import 'package:car_wash_partner/app/theme/app_theme.dart';

/// Partner adds one of HIS technicians.
///
/// Same details the admin portal asks for (name, designation, mobile, password,
/// city, address, service areas). The technician is created as PENDING and can
/// only log in to the technician app after the admin approves him.
class AddTechnicianView extends GetView<AddTechnicianController> {
  const AddTechnicianView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(
        title: Text("add_technician".tr),
        centerTitle: true,
        backgroundColor: AppColors.bgLight,
      ),
      body: Obx(
        () => SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3CD),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 18,
                      color: Color(0xFFB45309),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "technician_needs_admin_approval".tr,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFB45309),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _field(
                "first_name".tr,
                controller.firstNameCtrl,
                key: 'firstName',
              ),
              _field("last_name".tr, controller.lastNameCtrl, key: 'lastName'),
              _field(
                "designation".tr,
                controller.designationCtrl,
                key: 'designation',
              ),
              _field(
                "mobile_number".tr,
                controller.mobileCtrl,
                key: 'mobile',
                keyboard: TextInputType.phone,
                hint: "501234567",
                prefix: "+966 ",
              ),
              _field(
                "user_id".tr,
                controller.userIdCtrl,
                key: 'userId',
                hint: "tech_001",
              ),
              Padding(
                padding: const EdgeInsets.only(left: 4, bottom: 14),
                child: Text(
                  "user_id_login_hint".tr,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
              _passwordField(key: 'password'),
              _field(
                "confirm_password".tr,
                controller.confirmPasswordCtrl,
                key: 'confirmPassword',
                obscure: controller.obscurePassword.value,
              ),
              _field("city".tr, controller.cityCtrl),
              _field("address".tr, controller.addressCtrl, maxLines: 2),
              const SizedBox(height: 8),
              Text(
                "service_areas".tr,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              _areasSelector(),
              if (controller.errors['serviceAreas'] != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    controller.errors['serviceAreas']!,
                    style: const TextStyle(fontSize: 12, color: Colors.red),
                  ),
                ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: controller.isSubmitting.value
                      ? null
                      : () async {
                          final added = await controller.submit();
                          if (added) Get.back(result: true);
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondaryLight,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: controller.isSubmitting.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          "add_technician".tr,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(
    String label,
    TextEditingController textController, {
    String? key,
    TextInputType? keyboard,
    String? hint,
    String? prefix,
    int maxLines = 1,
    bool obscure = false,
  }) {
    final error = key == null ? null : controller.errors[key];
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: textController,
            keyboardType: keyboard,
            maxLines: obscure ? 1 : maxLines,
            obscureText: obscure,
            decoration: InputDecoration(
              labelText: label,
              hintText: hint,
              prefixText: prefix,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              errorText: error,
            ),
          ),
        ],
      ),
    );
  }

  Widget _passwordField({required String key}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller.passwordCtrl,
        obscureText: controller.obscurePassword.value,
        decoration: InputDecoration(
          labelText: "password".tr,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          errorText: controller.errors[key],
          suffixIcon: IconButton(
            icon: Icon(
              controller.obscurePassword.value
                  ? Icons.visibility_off
                  : Icons.visibility,
            ),
            onPressed: () => controller.obscurePassword.value =
                !controller.obscurePassword.value,
          ),
        ),
      ),
    );
  }

  Widget _areasSelector() {
    if (controller.isLoadingAreas.value) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (controller.areas.isEmpty) {
      return Text(
        "no_service_areas_available".tr,
        style: const TextStyle(fontSize: 13, color: Colors.grey),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: controller.areas.map((AssignableArea area) {
        final selected = controller.selectedAreaIds.contains(area.id);
        return FilterChip(
          label: Text(area.label(controller.isArabic)),
          selected: selected,
          backgroundColor: Colors.white,
          onSelected: (_) => controller.toggleArea(area.id),
          selectedColor: AppColors.primaryLight,
          checkmarkColor: AppColors.secondaryLight,
        );
      }).toList(),
    );
  }
}
