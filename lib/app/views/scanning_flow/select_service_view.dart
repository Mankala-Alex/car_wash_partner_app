import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_wash_partner/app/controllers/scanning_flow/select_service_controller.dart';
import 'package:car_wash_partner/app/custome_widgets/add_partner_service_dialog.dart';
import 'package:car_wash_partner/app/custome_widgets/riyal_amount.dart';
import 'package:car_wash_partner/app/helpers/flutter_toast.dart';
import 'package:car_wash_partner/app/models/profile/all_services_model.dart';
import 'package:car_wash_partner/app/routes/app_routes.dart';
import 'package:car_wash_partner/app/theme/app_theme.dart';

class SelectServiceView extends GetView<SelectServiceController> {
  const SelectServiceView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      child: SafeArea(
        child: Scaffold(
          backgroundColor: AppColors.bgLight,
          appBar: AppBar(
            backgroundColor: AppColors.bgLight,
            elevation: 0,
            automaticallyImplyLeading: false,
            // leading: GestureDetector(
            //   onTap: () => Get.back(),
            //   child: const Icon(Icons.arrow_back, color: Colors.black),
            // ),
            centerTitle: true,
            title: Text(
              "select_services".tr,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.black,
              ),
            ),
          ),
          body: Obx(() {
            // ONE scroll region for the whole screen: services, actions and
            // the cost breakdown all flow together. Nothing is pinned to the
            // bottom, and there is no nested scroll view anywhere.
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ================= WASH PACKAGES =================
                  const SizedBox(height: 10),
                  Text(
                    "wash_packages".tr,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 15),

                  const Divider(color: AppColors.bgBlackLight, thickness: 1),
                  const SizedBox(height: 15),

                  // Coupon note: which services this coupon can be used for.
                  Obx(() {
                    if (!controller.hasCouponRestriction) {
                      return const SizedBox.shrink();
                    }
                    return Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 15),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7E6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFF5D9B3)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline,
                            size: 18,
                            color: Colors.orange,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              controller.usableServiceNames.isEmpty
                                  ? "coupon_limited_services".tr
                                  : controller.usableServiceNames.join(', '),
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (controller.services.isEmpty) {
                      return Center(child: Text("no_services_available".tr));
                    }

                    return Column(
                      children: controller.services.map((service) {
                        final allowed = controller.isServiceAllowed(service);
                        final selected =
                            controller.selectedService.value?.id == service.id;

                        return _serviceTile(
                          service: service,
                          selected: selected,
                          allowed: allowed,
                          onTap: () => controller.selectService(service),
                        );
                      }).toList(),
                    );
                  }),

                  const SizedBox(height: 10),

                  // ================= ACTIONS =================
                  // Plain card in the normal flow (no bottom sheet, no
                  // separate scroll area).
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: Color(0xfffff3e3),
                      borderRadius: BorderRadius.all(Radius.circular(20)),
                    ),
                    child: Column(
                      children: [
                        // ================= ADD SERVICE =================
                        // The service itself is chosen from the admin catalog
                        // ("Services & Pricing"); only the price is editable.
                        // Services the coupon does not cover stay greyed out.
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final added = await Get.dialog<bool>(
                                AddPartnerServiceDialog(
                                  existingCatalogServiceIds: controller.services
                                      .map((service) => service.serviceId)
                                      .whereType<String>()
                                      .toList(),
                                  allowedServiceIds: controller.usableServiceIds
                                      .toList(),
                                  allowedServiceNames: controller
                                      .usableServiceNames
                                      .toList(),
                                ),
                              );

                              if (added == true) {
                                await controller.fetchServices();
                              }
                            },
                            icon: const Icon(
                              Icons.add,
                              color: Colors.black,
                              size: 20,
                            ),
                            label: Text(
                              "add_service".tr,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              side: const BorderSide(
                                color: AppColors.secondaryLight,
                                width: 1.5,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        GestureDetector(
                          onTap: () {
                            if (controller.selectedService.value == null) {
                              errorToast(
                                "please_select_a_service_to_continue".tr,
                              );
                              return;
                            }

                            if (!controller.isServiceAllowed(
                              controller.selectedService.value!,
                            )) {
                              errorToast("coupon_service_not_eligible".tr);
                              return;
                            }

                            Get.toNamed(
                              Routes.paymentScreen,
                              arguments: {
                                "coupon_code": controller.couponCode,
                                "partner_id":
                                    controller.partnerId, // ✅ ADD THIS
                                "service": controller.selectedService.value,
                                "original_amount": controller.originalPrice,
                                "final_amount": controller.totalAfterDiscount,
                                "discount_percent": controller.discountPercent,
                                "booking_code": controller.bookingCode,
                                "customer_name": controller.customerName,
                                "vehicle_name": controller.vehicleName,
                                "vehicle_number": controller.vehicleNumber,
                              },
                            );
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryLight,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Center(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "confirm_order".tr,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.arrow_forward,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // ================= CANCEL =================
                        // Leave the flow and go back to the partner home screen.
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () => Get.offAllNamed(Routes.dashboard),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black87,
                              side: const BorderSide(
                                color: AppColors.secondaryLight,
                                width: 1.5,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              "cancel".tr,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // COST BREAKDOWN BOX
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: AppColors.bgLightSecondaryLight,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "cost_breakdown".tr,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18,
                                ),
                              ),
                              const SizedBox(height: 18),

                              // Original Price
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text("original_price".tr),
                                  RiyalAmount(
                                    controller.originalPrice.toStringAsFixed(2),
                                    textStyle: const TextStyle(
                                      decoration: TextDecoration.lineThrough,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // Discount
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.local_offer,
                                        size: 18,
                                        color: AppColors.blue,
                                      ),
                                      const SizedBox(width: 6),
                                      Text("partner_discount".tr),
                                    ],
                                  ),
                                  Text(
                                    "-${controller.discountPercent}%",
                                    style: const TextStyle(
                                      color: AppColors.successLight,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),

                              // Total
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "total_to_pay".tr,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 18,
                                    ),
                                  ),
                                  RiyalAmount(
                                    controller.totalAfterDiscount
                                        .toStringAsFixed(2),
                                    textStyle: const TextStyle(
                                      color: AppColors.successLight,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          "discount_automatically_applied_for_qr_code_customers"
                              .tr,
                          style: const TextStyle(color: Colors.blue),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }

  // ================= PACKAGE TILE =================
  // `allowed == false` means the scanned coupon cannot be used for this
  // service: the tile is greyed out and tapping it explains why.
  Widget _serviceTile({
    required AllServicesModel service,
    required bool selected,
    required bool allowed,
    required VoidCallback onTap,
  }) {
    final description = (service.description ?? '').trim();

    return Opacity(
      // Grey out everything the coupon does not cover.
      opacity: allowed ? 1 : 0.45,
      child: GestureDetector(
        onTap: allowed ? onTap : null,
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: selected ? const Color(0xfffff7ed) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.secondaryLight : AppColors.borderGray,
              width: 2,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // LEFT — Expanded so a long name/description wraps instead of
              // overflowing to the right.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.serviceName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (description.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          description,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    if (!allowed)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.lock_outline,
                              size: 14,
                              color: Colors.black54,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                "not_covered_by_coupon".tr,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              // RIGHT
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  RiyalAmount(
                    service.price.toStringAsFixed(2),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                    ),
                  ),
                  if (selected)
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Icon(Icons.check_circle, color: Colors.orange),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
