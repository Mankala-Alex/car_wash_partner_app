import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/dashboard/dashboard_controller.dart';
import '../../custome_widgets/riyal_amount.dart';
import '../../theme/app_theme.dart';

class Page1View extends GetView<DashboardController> {
  const Page1View({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: RefreshIndicator(
        onRefresh: controller.refreshHistory,
        color: AppColors.secondaryLight,
        backgroundColor: Colors.white,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ==================== SCANNER HEADER ====================
              GestureDetector(
                onTap: controller.onQrTap,
                child: Container(
                  width: double.infinity,
                  height: MediaQuery.of(context).size.height * 0.50,
                  decoration: const BoxDecoration(
                    color: AppColors.secondaryLight,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(28),
                      bottomRight: Radius.circular(28),
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Column(
                              children: [
                                Obx(() => AnimatedScale(
                                      scale: controller.qrScale.value,
                                      duration:
                                          const Duration(milliseconds: 150),
                                      curve: Curves.easeOut,
                                      child: Container(
                                        width: 260,
                                        height: 260,
                                        decoration: BoxDecoration(
                                          color: Colors.white
                                              .withValues(alpha: 0.15),
                                          borderRadius:
                                              BorderRadius.circular(22),
                                        ),
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            const Icon(
                                              Icons.qr_code_2_rounded,
                                              size: 200,
                                              color: Colors.white,
                                            ),
                                            Positioned(
                                              bottom: 10,
                                              child: Text(
                                                "tap_to_scan".tr,
                                                style: TextStyle(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.9),
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                    )),
                                const SizedBox(height: 30),
                                Text(
                                  "scan_customer_qr_code".tr,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // ==================== TODAY'S JOBS ====================
              // ==================== PREVIOUS SERVICE ====================
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  "previous_service".tr,
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                    fontSize: 20,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Obx(() {
                  if (controller.isHistoryLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (controller.historyList.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12.withValues(alpha: 0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          )
                        ],
                      ),
                      child: Center(
                        child: Text(
                          "no_previous_services".tr,
                          style: const TextStyle(color: Colors.black54),
                        ),
                      ),
                    );
                  }

                  final item = controller.historyList.first; // ✅ LATEST ITEM

                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.grey,
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // SERVICE + AMOUNT
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.serviceName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            RiyalAmount(
                              item.finalAmount.toStringAsFixed(2),
                              textStyle: const TextStyle(
                                color: Colors.orange,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        Text(
                          "${"customer".tr}: ${item.customerName}",
                          style: const TextStyle(color: Colors.black54),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          "${"vehicle".tr}: ${item.vehicleNumber}",
                          style: const TextStyle(color: Colors.black),
                        ),

                        const SizedBox(height: 6),

                        RiyalLabeledAmount(
                          "admin_payable".tr,
                          item.adminPayable.toStringAsFixed(2),
                          textStyle: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),

              const SizedBox(height: 30),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== JOB CARD ====================
  // Widget _jobCard(String name, String car, String time, String status) {
  //   return Container(
  //     padding: const EdgeInsets.all(16),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(18),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.black12.withOpacity(0.06),
  //           blurRadius: 10,
  //           offset: const Offset(0, 3),
  //         )
  //       ],
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         Text(name,
  //             style:
  //                 const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
  //         const SizedBox(height: 4),
  //         Text(car, style: const TextStyle(color: Colors.black54)),
  //         const SizedBox(height: 12),
  //         Row(
  //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //           children: [
  //             Row(
  //               children: [
  //                 const Icon(Icons.access_time,
  //                     size: 18, color: Colors.black45),
  //                 const SizedBox(width: 4),
  //                 Text(time, style: const TextStyle(color: Colors.black)),
  //               ],
  //             ),
  //             Container(
  //               padding:
  //                   const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  //               decoration: BoxDecoration(
  //                 color: status == "IN PROGRESS"
  //                     ? Colors.blue.withOpacity(0.15)
  //                     : Colors.orange.withOpacity(0.15),
  //                 borderRadius: BorderRadius.circular(20),
  //               ),
  //               child: Text(
  //                 status,
  //                 style: TextStyle(
  //                   color:
  //                       status == "IN PROGRESS" ? Colors.blue : Colors.orange,
  //                   fontWeight: FontWeight.bold,
  //                 ),
  //               ),
  //             ),
  //           ],
  //         )
  //       ],
  //     ),
  //   );
  // }

  // ==================== RECENT ACTIVITY CARD ====================
  // Widget _recentCard(IconData icon, String name, String subtitle) {
  //   return Container(
  //     padding: const EdgeInsets.all(16),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(16),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.black12.withOpacity(0.05),
  //           blurRadius: 8,
  //           offset: const Offset(0, 3),
  //         )
  //       ],
  //     ),
  //     child: Row(
  //       children: [
  //         CircleAvatar(
  //           radius: 20,
  //           backgroundColor: AppColors.secondaryLight.withOpacity(0.2),
  //           child: Icon(icon, color: Colors.green),
  //         ),
  //         const SizedBox(width: 12),
  //         Expanded(
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Text(name,
  //                   style: const TextStyle(
  //                     fontWeight: FontWeight.bold,
  //                     fontSize: 16,
  //                   )),
  //               Text(subtitle,
  //                   style: const TextStyle(
  //                     color: Colors.black54,
  //                   )),
  //             ],
  //           ),
  //         ),
  //         const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black26),
  //       ],
  //     ),
  //   );
  // }
}
