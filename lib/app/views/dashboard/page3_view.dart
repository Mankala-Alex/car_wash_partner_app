import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_wash_partner/app/custome_widgets/custome_confirmation_dialog.dart';
import 'package:car_wash_partner/app/routes/app_routes.dart';
import 'package:car_wash_partner/app/theme/app_theme.dart';
import '../../controllers/dashboard/dashboard_controller.dart';

class Page3View extends GetView<DashboardController> {
  const Page3View({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 24),

              // ================= PARTNER DETAILS =================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Partner + Code row
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            "partner".tr,
                            style: const TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Obx(
                          () => Text(
                            controller.partnerCode.value,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Company Name
                    Obx(
                      () => Text(
                        controller.companyName.value.isEmpty
                            ? "—"
                            : controller.companyName.value,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),

                    const SizedBox(height: 6),

                    // Owner
                    Obx(() {
                      final owner = controller.ownerName.value;
                      // The "owner" translation already ends with ':'.
                      final label = "owner".tr;
                      final separator = label.trim().endsWith(':') ? ' ' : ': ';

                      return Text(
                        "$label$separator${owner.isEmpty ? "—" : owner}",
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.blueGrey,
                          fontWeight: FontWeight.w500,
                        ),
                      );
                    }),

                    if (controller.city.value.isNotEmpty ||
                        controller.partnerStatus.value.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Obx(() {
                        final parts = [
                          controller.city.value,
                          controller.country.value,
                        ].where((value) => value.isNotEmpty).toList();

                        return Text(
                          parts.join(', '),
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // ================= ACCOUNT SETTINGS =================
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "account_settings".tr,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _settingsTile(
                      icon: Icons.person,
                      title: "personal_details".tr,
                      subtitle: "edit_profile_information".tr,
                      onTap: () {
                        Get.toNamed(Routes.personalDetails);
                      },
                    ),
                    _settingsTile(
                      icon: Icons.add,
                      title: "add_services".tr,
                      subtitle: "add_or_remove_services_offered".tr,
                      onTap: () {
                        Get.toNamed(Routes.allservices);
                      },
                    ),
                    _settingsTile(
                      icon: Icons.lock,
                      title: "change_password".tr,
                      subtitle: "update_security_credentials".tr,
                      onTap: () {
                        Get.toNamed(Routes.changePassword);
                      },
                    ),
                    _settingsTile(
                      icon: Icons.language,
                      title: "change_language".tr,
                      subtitle: "english".tr,
                      onTap: () {
                        Get.toNamed(Routes.langchange);
                      },
                    ),
                    _settingsTile(
                      icon: Icons.delete_forever,
                      title: "delete_account".tr,
                      subtitle: "permanently_delete_account".tr,
                      isLogout: true,
                      onTap: () {
                        Get.toNamed(Routes.deleteAccount);
                      },
                    ),
                    _settingsTile(
                      icon: Icons.logout,
                      title: "log_out".tr,
                      subtitle: "sign_out_of_your_account".tr,
                      isLogout: true,
                      onTap: () {
                        Get.dialog(
                          CustomConfirmationDialog(
                            header: "log_out".tr,
                            body: "are_you_sure_you_want_to_logout".tr,
                            yesText: "log_out".tr,
                            noText: "cancel".tr,
                            onYes: () {
                              Get.back(); // close dialog
                              controller.logout(); // actual logout
                            },
                            onNo: () {
                              Get.back(); // just close dialog
                            },
                          ),
                          barrierDismissible: false,
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // ================= SETTINGS TILE =================
  Widget _settingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    bool isLogout = false,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.grey, blurRadius: 1, offset: Offset(0, 2)),
        ],
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isLogout ? AppColors.errorLight : AppColors.secondaryLight,
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
