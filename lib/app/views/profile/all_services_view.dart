import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_wash_partner/app/controllers/profile/all_services_controller.dart';
import 'package:car_wash_partner/app/custome_widgets/riyal_amount.dart';
import 'package:car_wash_partner/app/custome_widgets/washgate_loader.dart';
import 'package:car_wash_partner/app/theme/app_theme.dart';
import 'package:car_wash_partner/app/views/profile/add_service_view.dart';

class AllServicesView extends GetView<AllServicesController> {
  const AllServicesView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(
        title: Text("partner_services".tr),
        centerTitle: true,
        backgroundColor: AppColors.bgLight,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const WashGateFullScreenLoader();
        }

        if (controller.services.isEmpty) {
          return Center(
            child: Text("no_services_added_yet".tr),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.services.length,
          itemBuilder: (context, index) {
            final service = controller.services[index];

            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          service.serviceName,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),

                      // 🔥 ACTION BUTTONS
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () async {
                              final updated = await Get.dialog(
                                AddServiceView(
                                  isEdit: true,
                                  service: service,
                                ),
                              );

                              if (updated == true) {
                                controller.fetchServices();
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              Get.dialog(
                                AlertDialog(
                                  title: Text("delete_service".tr),
                                  content: Text(
                                      "are_you_sure_you_want_to_delete_this_service"
                                          .tr),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Get.back(),
                                      child: Text("cancel".tr),
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        Get.back();
                                        controller.deleteService(service.id);
                                      },
                                      child: Text(
                                        "delete".tr,
                                        style:
                                            const TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (service.description != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      service.description!,
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                  const SizedBox(height: 10),
                  RiyalAmount(
                    "${service.price}",
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.successLight,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final added = await Get.dialog(const AddServiceView());
          if (added == true) {
            controller.fetchServices();
          }
        },
        backgroundColor: AppColors.secondaryLight,
        icon: const Icon(Icons.add, color: Colors.white),
        label: SizedBox(
          width: 90, // 👈 controls wrap width
          child: Text(
            "add_service".tr,
            textAlign: TextAlign.center,
            maxLines: 2, // 👈 allows wrap
            overflow: TextOverflow.visible,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
