import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_wash_partner/app/controllers/scanning_flow/select_service_controller.dart';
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
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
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

                        const Divider(
                            color: AppColors.bgBlackLight, thickness: 1),
                        const SizedBox(height: 15),

                        Obx(() {
                          if (controller.isLoading.value) {
                            return const Center(
                                child: CircularProgressIndicator());
                          }

                          if (controller.services.isEmpty) {
                            return Center(
                                child: Text("no_services_available".tr));
                          }

                          return Column(
                            children: controller.services.map((service) {
                              final selected =
                                  controller.selectedService.value?.id ==
                                      service.id;

                              return _serviceTile(
                                service: service,
                                selected: selected,
                                onTap: () => controller.selectService(service),
                              );
                            }).toList(),
                          );
                        }),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),

                // ================= BOTTOM BAR =================
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Color(0xfffff3e3),
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20)),
                  ),
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (controller.selectedService.value == null) {
                            Get.snackbar("select_service".tr,
                                "please_select_a_service_to_continue".tr);
                            return;
                          }

                          Get.toNamed(
                            Routes.paymentScreen,
                            arguments: {
                              "coupon_code": controller.couponCode,
                              "partner_id": controller.partnerId, // ✅ ADD THIS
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
                                      fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(width: 8),
                                const Icon(Icons.arrow_forward,
                                    color: Colors.white),
                              ],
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("original_price".tr),
                                Text(
                                  "\$${controller.originalPrice.toStringAsFixed(2)}",
                                  style: const TextStyle(
                                      decoration: TextDecoration.lineThrough),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            // Discount
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.local_offer,
                                        size: 18, color: AppColors.blue),
                                    const SizedBox(width: 6),
                                    Text("partner_discount".tr),
                                  ],
                                ),
                                Text(
                                  "-${controller.discountPercent}%",
                                  style: const TextStyle(
                                      color: AppColors.successLight),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // Total
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "total_to_pay".tr,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 18),
                                ),
                                Text(
                                  "\$ ${controller.totalAfterDiscount.toStringAsFixed(2)}",
                                  style: const TextStyle(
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
                )
              ],
            );
          }),
        ),
      ),
    );
  }

  // ================= PACKAGE TILE =================
  Widget _serviceTile({
    required AllServicesModel service,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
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
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // LEFT
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.serviceName,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700),
                ),
                if (service.description != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      service.description!,
                      style:
                          const TextStyle(color: Colors.black54, fontSize: 14),
                    ),
                  ),
              ],
            ),

            // RIGHT
            Row(
              children: [
                Text(
                  "₹${service.price.toStringAsFixed(2)}",
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 17),
                ),
                const SizedBox(width: 8),
                if (selected)
                  const Icon(Icons.check_circle, color: Colors.orange),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
