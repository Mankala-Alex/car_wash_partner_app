import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_wash_partner/app/controllers/technicians/technician_details_controller.dart';
import 'package:car_wash_partner/app/custome_widgets/riyal_amount.dart';
import 'package:car_wash_partner/app/custome_widgets/technician_job_status_chip.dart';
import 'package:car_wash_partner/app/custome_widgets/washgate_loader.dart';
import 'package:car_wash_partner/app/helpers/phone_actions.dart';
import 'package:car_wash_partner/app/models/technician/technician_activity_model.dart';
import 'package:car_wash_partner/app/models/technician/technician_model.dart';
import 'package:car_wash_partner/app/theme/app_theme.dart';

/// "Technician details" — who he is, what he is doing RIGHT NOW, his work
/// counters and every job he accepted or rejected (tap a job for its details).
class TechnicianDetailsView extends GetView<TechnicianDetailsController> {
  const TechnicianDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(
        title: Text(
          "technician_details".tr,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        backgroundColor: AppColors.bgLight,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const WashGateFullScreenLoader();
        }

        final technician = controller.technician.value;
        final status = controller.currentStatus.value;
        final currentJob = status?.currentJob;

        return RefreshIndicator(
          onRefresh: controller.refreshAll,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              if (technician != null) _heroCard(technician, status),
              if (currentJob != null) ...[
                const SizedBox(height: 12),
                _currentJobCard(currentJob),
              ],
              if (technician != null) ...[
                const SizedBox(height: 12),
                _detailsCard(technician),
              ],
              const SizedBox(height: 14),
              _summaryCard(controller.stats.value),
              const SizedBox(height: 18),
              _jobsHeader(),
              const SizedBox(height: 10),
              _filterChips(),
              const SizedBox(height: 12),
              _jobsSection(),
            ],
          ),
        );
      }),
    );
  }

  // -------------------------------------------------------------------------
  // Hero: who he is + what he is doing right now
  // -------------------------------------------------------------------------

  Widget _heroCard(
    TechnicianModel technician,
    TechnicianCurrentStatus? status,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF9A2A), Color(0xFFFFBE72)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33FF9A2A),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _avatar(technician),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      technician.fullName.isEmpty ? "-" : technician.fullName,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        technician.designation,
                        technician.empCode,
                      ].where((part) => part.trim().isNotEmpty).join("  •  "),
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              _approvalPill(technician),
            ],
          ),
          const SizedBox(height: 14),
          _statusBanner(status),
        ],
      ),
    );
  }

  /// "Free" / "Assigned" / "At customer" / "Washing now", colour coded.
  Widget _statusBanner(TechnicianCurrentStatus? status) {
    final code = status?.code ?? TechnicianCurrentStatus.free;

    final style = switch (code) {
      TechnicianCurrentStatus.onJob => (
        tint: const Color(0xFFB45309),
        background: const Color(0xFFFEF3C7),
        icon: Icons.local_car_wash,
        label: "live_status_on_job".tr,
        hint: "live_status_on_job_hint".tr,
      ),
      TechnicianCurrentStatus.atCustomer => (
        tint: const Color(0xFF0C8CE9),
        background: const Color(0xFFE0F2FE),
        icon: Icons.place,
        label: "live_status_at_customer".tr,
        hint: "live_status_at_customer_hint".tr,
      ),
      TechnicianCurrentStatus.accepted => (
        tint: const Color(0xFF7C3AED),
        background: const Color(0xFFEDE9FE),
        icon: Icons.directions_car,
        label: "live_status_accepted".tr,
        hint: "live_status_accepted_hint".tr,
      ),
      _ => (
        tint: const Color(0xFF047857),
        background: const Color(0xFFD1FAE5),
        icon: Icons.check_circle,
        label: "live_status_free".tr,
        hint: "live_status_free_hint".tr,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: style.background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(style.icon, size: 18, color: style.tint),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  style.label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: style.tint,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  style.hint,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textLightGrayLight,
                  ),
                ),
              ],
            ),
          ),
          if ((status?.activeCount ?? 0) > 1)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: style.background,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                "${status!.activeCount}",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: style.tint,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// The job he is holding right now (tap to open it).
  Widget _currentJobCard(TechnicianActiveJob job) {
    final serviceName = job.serviceLabel(controller.isArabic);

    return InkWell(
      onTap: () => controller.openJobById(job.id),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF7ED),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFFFD7A8)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.play_circle_fill,
                  size: 18,
                  color: AppColors.secondaryLight,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    "current_job".tr,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TechnicianJobStatusChip(status: job.status, compact: true),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              serviceName.isEmpty ? "service_details".tr : serviceName,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            if ((job.customerName ?? '').isNotEmpty)
              _jobLine(Icons.person_outline, job.customerName!),
            if ((job.scheduledAt12h ?? '').isNotEmpty)
              _jobLine(Icons.event_outlined, job.scheduledAt12h!),
            if ((job.address ?? '').isNotEmpty)
              _jobLine(Icons.place_outlined, job.address!, maxLines: 2),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  job.bookingCode,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textLightGrayLight,
                  ),
                ),
                const Spacer(),
                Text(
                  "view_details".tr,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondaryLight,
                  ),
                ),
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

  /// Contact + area details (tap the phone row to call him).
  Widget _detailsCard(TechnicianModel technician) {
    final phone = technician.contactNumber.trim();
    final rows = <Widget>[
      if (phone.isNotEmpty)
        _infoRow(
          Icons.phone_outlined,
          phone,
          onTap: () =>
              showContactActions(phone: phone, name: technician.fullName),
          trailingIcon: Icons.call,
        ),
      if ((technician.userId ?? '').isNotEmpty)
        _infoRow(Icons.badge_outlined, "${"user_id".tr}: ${technician.userId}"),
      if (technician.city != null && technician.city!.trim().isNotEmpty)
        _infoRow(Icons.location_city_outlined, technician.city!),
      if (technician.address != null && technician.address!.trim().isNotEmpty)
        _infoRow(Icons.home_outlined, technician.address!),
      if (technician.areaNames.isNotEmpty)
        _infoRow(Icons.place_outlined, technician.areaNames.join(", ")),
    ];

    final hasWarning =
        technician.isPending ||
        (technician.isRejected &&
            (technician.rejectionReason ?? '').isNotEmpty);

    if (rows.isEmpty && !hasWarning) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...rows,
          if (technician.isPending)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                "waiting_for_admin_approval_hint".tr,
                style: const TextStyle(fontSize: 12, color: Color(0xFFB45309)),
              ),
            ),
          if (technician.isRejected &&
              (technician.rejectionReason ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                "${"rejected_reason".tr}: ${technician.rejectionReason}",
                style: const TextStyle(fontSize: 12, color: Colors.red),
              ),
            ),
        ],
      ),
    );
  }

  Widget _avatar(TechnicianModel technician) {
    final initials = technician.fullName
        .split(" ")
        .where((part) => part.trim().isNotEmpty)
        .take(2)
        .map((part) => part.trim()[0].toUpperCase())
        .join();

    return Container(
      width: 54,
      height: 54,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(27),
      ),
      child: Text(
        initials.isEmpty ? "?" : initials,
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: AppColors.secondaryLight,
        ),
      ),
    );
  }

  Widget _approvalPill(TechnicianModel technician) {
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

  Widget _infoRow(
    IconData icon,
    String text, {
    VoidCallback? onTap,
    IconData? trailingIcon,
  }) {
    final row = Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.textLightGrayLight),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
          ),
          if (trailingIcon != null)
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF4FF),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(trailingIcon, size: 15, color: AppColors.blue),
            ),
        ],
      ),
    );

    if (onTap == null) return row;
    return InkWell(onTap: onTap, child: row);
  }

  // -------------------------------------------------------------------------
  // Work summary
  // -------------------------------------------------------------------------

  Widget _summaryCard(TechnicianStats stats) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.insights_outlined,
                size: 18,
                color: AppColors.secondaryLight,
              ),
              const SizedBox(width: 6),
              Text(
                "work_summary".tr,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // The four numbers a partner looks at first.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _primaryStat(
                Icons.work_outline,
                "total_jobs".tr,
                "${stats.total}",
                const Color(0xFF334155),
                const Color(0xFFF1F5F9),
              ),
              _primaryStat(
                Icons.check_circle_outline,
                "accepted_jobs".tr,
                "${stats.accepted}",
                AppColors.blue,
                const Color(0xFFEAF4FF),
              ),
              _primaryStat(
                Icons.verified_outlined,
                "completed_jobs".tr,
                "${stats.completed}",
                AppColors.textGreenLight,
                const Color(0xFFD1FAE5),
              ),
              _primaryStat(
                Icons.cancel_outlined,
                "rejected_jobs".tr,
                "${stats.rejected}",
                AppColors.errorLight,
                const Color(0xFFFEE2E2),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _miniChip(
                "job_status_in_progress".tr,
                "${stats.inProgress}",
                const Color(0xFFB45309),
                const Color(0xFFFEF3C7),
              ),
              _miniChip(
                "job_status_cancelled".tr,
                "${stats.cancelled}",
                AppColors.textLightGrayLight,
                const Color(0xFFF3F4F6),
              ),
              _miniChip(
                "acceptance_rate".tr,
                "${stats.acceptanceRate}%",
                const Color(0xFF0F766E),
                const Color(0xFFCCFBF1),
              ),
              if (stats.reviewsCount > 0)
                _miniChip(
                  "customer_rating".tr,
                  "${stats.averageRating?.toStringAsFixed(1) ?? '-'} ★",
                  const Color(0xFFB45309),
                  const Color(0xFFFFF7ED),
                ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.payments_outlined,
                size: 16,
                color: AppColors.textLightGrayLight,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  "completed_amount".tr,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textLightGrayLight,
                  ),
                ),
              ),
              RiyalAmount(
                stats.completedAmount.toStringAsFixed(2),
                textStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// One of the four headline numbers (icon + value + label).
  Widget _primaryStat(
    IconData icon,
    String label,
    String value,
    Color tint,
    Color background,
  ) {
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 18, color: tint),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: tint,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(
              fontSize: 10.5,
              height: 1.15,
              color: AppColors.textLightGrayLight,
            ),
          ),
        ],
      ),
    );
  }

  /// Small secondary metric pill (in progress / cancelled / rate / rating).
  Widget _miniChip(String label, String value, Color tint, Color background) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textLightGrayLight,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: tint,
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Filters + jobs
  // -------------------------------------------------------------------------

  Widget _jobsHeader() {
    return Row(
      children: [
        const Icon(Icons.history, size: 18, color: AppColors.secondaryLight),
        const SizedBox(width: 6),
        Text(
          "job_history".tr,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }

  Widget _filterChips() {
    // NOTE: the chips must be *built* inside the Obx callback. A lazy
    // `ListView.builder`/`itemBuilder` would read `selectedFilter` and the
    // counters during layout (after the Obx build finished), so no observable
    // gets subscribed -> "[Get] the improper use of a GetX has been detected"
    // and the chips never repaint. The list is fixed (6 chips), so building
    // them eagerly is free.
    return Obx(() {
      final selected = controller.selectedFilter.value;

      return SizedBox(
        height: 36,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final key in TechnicianDetailsController.filterKeys)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _filterChip(key, selected == key),
                ),
            ],
          ),
        ),
      );
    });
  }

  Widget _filterChip(String key, bool isSelected) {
    return GestureDetector(
      onTap: () => controller.selectFilter(key),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.secondaryLight
              : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          "${controller.filterLabel(key)} (${controller.countFor(key)})",
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textLightGrayLight,
          ),
        ),
      ),
    );
  }

  Widget _jobsSection() {
    return Obx(() {
      if (controller.isLoadingJobs.value) {
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Center(child: CircularProgressIndicator()),
        );
      }

      if (controller.jobs.isEmpty) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
          decoration: _cardDecoration,
          child: Column(
            children: [
              const Icon(
                Icons.assignment_outlined,
                size: 44,
                color: Colors.grey,
              ),
              const SizedBox(height: 8),
              Text(
                "no_jobs_found".tr,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textLightGrayLight,
                ),
              ),
            ],
          ),
        );
      }

      return Column(
        children: [
          ...controller.jobs.map(_jobCard),
          if (controller.hasMore.value)
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 8),
              child: TextButton(
                onPressed: controller.isLoadingMore.value
                    ? null
                    : controller.loadMore,
                child: controller.isLoadingMore.value
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text("load_more".tr),
              ),
            ),
        ],
      );
    });
  }

  Widget _jobCard(TechnicianJobModel job) {
    final serviceName = job.serviceLabel(controller.isArabic);

    return InkWell(
      onTap: () => controller.openJob(job),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: _cardDecoration,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: job.isRejectedByTechnician
                        ? const Color(0xFFFEE2E2)
                        : const Color(0xFFFFF5F1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    job.isRejectedByTechnician
                        ? Icons.undo
                        : job.isCompleted
                        ? Icons.check
                        : Icons.local_car_wash_outlined,
                    size: 17,
                    color: job.isRejectedByTechnician
                        ? AppColors.errorLight
                        : AppColors.secondaryLight,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        serviceName.isEmpty
                            ? "service_details".tr
                            : serviceName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        job.bookingCode,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textLightGrayLight,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                TechnicianJobStatusChip(
                  status: job.status,
                  rejected: job.isRejectedByTechnician,
                  compact: true,
                ),
              ],
            ),
            const SizedBox(height: 10),
            if ((job.customerName ?? '').isNotEmpty)
              _jobLine(Icons.person_outline, job.customerName!),
            if ((job.scheduledAt12h ?? '').isNotEmpty)
              _jobLine(Icons.event_outlined, job.scheduledAt12h!),
            if ((job.address ?? '').isNotEmpty)
              _jobLine(Icons.place_outlined, job.address!, maxLines: 2),
            if (job.isRejectedByTechnician &&
                (job.rejectionReason ?? '').isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2, bottom: 2),
                child: _jobLine(
                  Icons.info_outline,
                  "${"rejected_reason".tr}: ${job.rejectionReason}",
                  maxLines: 2,
                  color: const Color(0xFFB91C1C),
                ),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                RiyalAmount(
                  job.amount.toStringAsFixed(2),
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  "view_details".tr,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondaryLight,
                  ),
                ),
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

  Widget _jobLine(
    IconData icon,
    String text, {
    int maxLines = 1,
    Color color = Colors.black87,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: AppColors.textLightGrayLight),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.5, color: color),
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration get _cardDecoration => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    boxShadow: const [
      BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 4)),
    ],
  );
}
