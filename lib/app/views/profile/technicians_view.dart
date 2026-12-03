import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_wash_partner/app/controllers/technicians/technician_list_controller.dart';
import 'package:car_wash_partner/app/custome_widgets/washgate_loader.dart';
import 'package:car_wash_partner/app/models/technician/technician_activity_model.dart';
import 'package:car_wash_partner/app/models/technician/technician_model.dart';
import 'package:car_wash_partner/app/routes/app_routes.dart';
import 'package:car_wash_partner/app/theme/app_theme.dart';

/// "My Technicians" — the technicians this partner added from the app.
///
/// A technician stays PENDING (amber) until the admin approves him from the
/// admin portal; only then can he log in to the technician app. The partner gets
/// a push notification when the admin approves or rejects him.
class TechniciansView extends GetView<TechnicianListController> {
  const TechniciansView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(
        title: Text("my_technicians".tr),
        centerTitle: true,
        backgroundColor: AppColors.bgLight,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const WashGateFullScreenLoader();
        }

        if (controller.technicians.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.engineering_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "no_technicians_added_yet".tr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "add_technician_hint".tr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.fetchTechnicians,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.technicians.length,
            itemBuilder: (context, index) =>
                _technicianCard(controller.technicians[index]),
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final added = await Get.toNamed(Routes.addTechnician);
          if (added == true) controller.fetchTechnicians();
        },
        backgroundColor: AppColors.secondaryLight,
        icon: const Icon(Icons.person_add_alt_1, color: Colors.white),
        label: Text(
          "add_technician".tr,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _technicianCard(TechnicianModel technician) {
    // Tapping the card opens the full details: work summary (accepted /
    // rejected / completed ...) plus the list of every job he did.
    return GestureDetector(
      onTap: () => Get.toNamed(Routes.technicianDetails, arguments: technician),
      child: Container(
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    technician.fullName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _statusPill(technician),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _confirmDelete(technician),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              "${technician.designation}  •  ${technician.contactNumber}",
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 8),
            _liveStatusRow(technician.currentStatus),
            if ((technician.userId ?? '').isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                "${"user_id".tr}: ${technician.userId}",
                style: const TextStyle(fontSize: 13, color: Colors.black87),
              ),
            ],
            if ((technician.areaNames).isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.place_outlined,
                    size: 16,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      technician.areaNames.join(", "),
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (technician.isPending) ...[
              const SizedBox(height: 10),
              Text(
                "waiting_for_admin_approval_hint".tr,
                style: const TextStyle(fontSize: 12, color: Color(0xFFB45309)),
              ),
            ],
            if (technician.isRejected &&
                (technician.rejectionReason ?? '').isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                "${"rejected_reason".tr}: ${technician.rejectionReason}",
                style: const TextStyle(fontSize: 12, color: Colors.red),
              ),
            ],
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.insights_outlined,
                  size: 16,
                  color: AppColors.secondaryLight,
                ),
                const SizedBox(width: 5),
                Text(
                  "view_work_history".tr,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondaryLight,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: AppColors.secondaryLight,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// "Free" / "Assigned" / "At customer" / "Washing now" + what he is on.
  Widget _liveStatusRow(TechnicianCurrentStatus? status) {
    final code = status?.code ?? TechnicianCurrentStatus.free;

    final style = switch (code) {
      TechnicianCurrentStatus.onJob => (
          tint: const Color(0xFFB45309),
          background: const Color(0xFFFEF3C7),
          icon: Icons.local_car_wash,
          label: "live_status_on_job".tr,
        ),
      TechnicianCurrentStatus.atCustomer => (
          tint: const Color(0xFF0C8CE9),
          background: const Color(0xFFE0F2FE),
          icon: Icons.place,
          label: "live_status_at_customer".tr,
        ),
      TechnicianCurrentStatus.accepted => (
          tint: const Color(0xFF7C3AED),
          background: const Color(0xFFEDE9FE),
          icon: Icons.directions_car,
          label: "live_status_accepted".tr,
        ),
      _ => (
          tint: const Color(0xFF047857),
          background: const Color(0xFFD1FAE5),
          icon: Icons.check_circle,
          label: "live_status_free".tr,
        ),
    };

    final currentJob = status?.currentJob;
    final jobSummary = currentJob == null
        ? null
        : [
            currentJob.serviceLabel(Get.locale?.languageCode == 'ar'),
            currentJob.scheduledAt12h ?? '',
          ].where((part) => part.trim().isNotEmpty).join('  •  ');

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: style.background,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(style.icon, size: 13, color: style.tint),
              const SizedBox(width: 4),
              Text(
                style.label,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: style.tint,
                ),
              ),
            ],
          ),
        ),
        if ((jobSummary ?? '').isNotEmpty) ...[
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              jobSummary!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, color: Colors.black54),
            ),
          ),
        ],
      ],
    );
  }

  Widget _statusPill(TechnicianModel technician) {
    final Color background;
    final Color textColor;
    final String label;

    if (technician.isPending) {
      background = const Color(0xFFFFF3CD);
      textColor = const Color(0xFFB45309);
      label = "status_pending_approval".tr;
    } else if (technician.isRejected) {
      background = const Color(0xFFFEE2E2);
      textColor = const Color(0xFFB91C1C);
      label = "status_rejected".tr;
    } else {
      background = const Color(0xFFD1FAE5);
      textColor = const Color(0xFF047857);
      label = "status_approved".tr;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }

  void _confirmDelete(TechnicianModel technician) {
    Get.dialog(
      AlertDialog(
        title: Text("delete_technician".tr),
        content: Text("delete_technician_confirm".tr),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text("cancel".tr)),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteTechnician(technician.id);
            },
            child: Text("delete".tr, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
