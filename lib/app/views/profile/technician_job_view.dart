import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:car_wash_partner/app/config/environment.dart';
import 'package:car_wash_partner/app/controllers/technicians/technician_job_details_controller.dart';
import 'package:car_wash_partner/app/custome_widgets/riyal_amount.dart';
import 'package:car_wash_partner/app/custome_widgets/technician_job_status_chip.dart';
import 'package:car_wash_partner/app/custome_widgets/washgate_loader.dart';
import 'package:car_wash_partner/app/helpers/phone_actions.dart';
import 'package:car_wash_partner/app/models/technician/technician_activity_model.dart';
import 'package:car_wash_partner/app/theme/app_theme.dart';

/// Full details of ONE job: customer, address, money, media, review.
class TechnicianJobDetailsView extends GetView<TechnicianJobDetailsController> {
  const TechnicianJobDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgLight,
      appBar: AppBar(
        title: Text(
          "job_details".tr,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        backgroundColor: AppColors.bgLight,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const WashGateFullScreenLoader();
        }

        final detail = controller.detail.value;
        if (detail == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.grey),
                  const SizedBox(height: 10),
                  Text(
                    "failed_to_load_job_details".tr,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.textLightGrayLight),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: controller.fetchDetail,
                    child: Text("retry".tr),
                  ),
                ],
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.fetchDetail,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _headerCard(detail),
              const SizedBox(height: 14),
              _customerCard(detail),
              const SizedBox(height: 14),
              _serviceCard(detail),
              const SizedBox(height: 14),
              _addressCard(detail),
              const SizedBox(height: 14),
              _moneyCard(detail),
              if (detail.cancellationReason != null ||
                  detail.cancellationStatus != null) ...[
                const SizedBox(height: 14),
                _cancellationCard(detail),
              ],
              if (detail.review != null) ...[
                const SizedBox(height: 14),
                _reviewCard(detail.review!),
              ],
              const SizedBox(height: 14),
              _mediaCard(detail),
              const SizedBox(height: 24),
            ],
          ),
        );
      }),
    );
  }

  // -------------------------------------------------------------------------
  // Cards
  // -------------------------------------------------------------------------

  Widget _headerCard(TechnicianJobDetailModel detail) {
    final serviceName = detail.serviceLabel(controller.isArabic);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  serviceName.isEmpty ? "service_details".tr : serviceName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TechnicianJobStatusChip(
                status: detail.job.status,
                rejected: detail.job.isRejectedByTechnician,
              ),
            ],
          ),
          const SizedBox(height: 8),
          _row("booking_code_label".tr, detail.job.bookingCode),
          if ((detail.job.scheduledAt12h ?? '').isNotEmpty)
            _row("scheduled_label".tr, detail.job.scheduledAt12h!),
          if (controller.technicianName.isNotEmpty)
            _row("technician".tr, controller.technicianName),
          if ((detail.customerPhone ?? '').isNotEmpty) ...[
            const SizedBox(height: 6),
            // _contactActions(detail.customerPhone!, detail.customerName),
          ],
        ],
      ),
    );
  }

  /// Call / WhatsApp bar — always reacts, even when the device has no dialler.
  // Widget _contactActions(String phone, String? name) {
  //   return Row(
  //     children: [
  //       Expanded(
  //         child: SizedBox(
  //           height: 42,
  //           child: ElevatedButton.icon(
  //             onPressed: () => showContactActions(phone: phone, name: name),
  //             style: ElevatedButton.styleFrom(
  //               backgroundColor: AppColors.secondaryLight,
  //               foregroundColor: Colors.white,
  //               elevation: 0,
  //               shape: RoundedRectangleBorder(
  //                 borderRadius: BorderRadius.circular(12),
  //               ),
  //             ),
  //             icon: const Icon(Icons.call, size: 17),
  //             label: Text(
  //               "call_customer".tr,
  //               style: const TextStyle(fontWeight: FontWeight.w700),
  //             ),
  //           ),
  //         ),
  //       ),
  //       const SizedBox(width: 10),
  //       // Expanded(
  //       //   child: SizedBox(
  //       //     height: 42,
  //       //     child: OutlinedButton.icon(
  //       //       onPressed: () => messageOnWhatsApp(phone),
  //       //       style: OutlinedButton.styleFrom(
  //       //         foregroundColor: AppColors.textLightBlueLight,
  //       //         side: const BorderSide(color: AppColors.borderLightGrayLight),
  //       //         shape: RoundedRectangleBorder(
  //       //           borderRadius: BorderRadius.circular(12),
  //       //         ),
  //       //       ),
  //       //       icon: const Icon(Icons.chat_bubble_outline, size: 17),
  //       //       label: Text("whatsapp".tr),
  //       //     ),
  //       //   ),
  //       // ),
  //     ],
  //   );
  // }

  Widget _customerCard(TechnicianJobDetailModel detail) {
    return _section(
      icon: Icons.person_outline,
      title: "customer_details".tr,
      children: [
        _row(
          "customer_name".tr,
          detail.customerName ?? detail.job.customerName ?? "-",
        ),
        if ((detail.customerPhone ?? '').isNotEmpty)
          _row(
            "customer_phone".tr,
            detail.customerPhone!,
            onTap: () => _call(detail.customerPhone!),
            trailing: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF4FF),
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(Icons.call, size: 15, color: AppColors.blue),
            ),
          ),
        if ((detail.customerEmail ?? '').isNotEmpty)
          _row("customer_email".tr, detail.customerEmail!),
        if ((detail.customerTotalVisits ?? 0) > 0)
          _row("total_visits".tr, "${detail.customerTotalVisits}"),
      ],
    );
  }

  Widget _serviceCard(TechnicianJobDetailModel detail) {
    final description = controller.isArabic &&
            (detail.serviceDescriptionAr ?? '').trim().isNotEmpty
        ? detail.serviceDescriptionAr!
        : detail.serviceDescription;

    return _section(
      icon: Icons.local_car_wash_outlined,
      title: "service_details".tr,
      children: [
        _row(
          "service_details".tr,
          detail.serviceLabel(controller.isArabic).isEmpty
              ? "-"
              : detail.serviceLabel(controller.isArabic),
        ),
        if ((description ?? '').isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              description!,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textLightGrayLight,
              ),
            ),
          ),
        if ((detail.job.vehicle ?? '').isNotEmpty)
          _row("job_vehicle".tr, detail.job.vehicle!),
        if ((detail.slotDate ?? '').isNotEmpty)
          _row("slot_date".tr, detail.slotDate!),
        if ((detail.slotTime ?? '').isNotEmpty)
          _row("slot_time".tr, detail.slotTime!),
      ],
    );
  }

  Widget _addressCard(TechnicianJobDetailModel detail) {
    final hasLocation = (detail.addressLine ?? '').isNotEmpty ||
        (detail.latitude != null && detail.longitude != null);

    return _section(
      icon: Icons.place_outlined,
      title: "address_details".tr,
      children: [
        if ((detail.addressLabel ?? '').isNotEmpty)
          _row("address_label".tr, detail.addressLabel!),
        if ((detail.addressLine ?? '').isNotEmpty)
          _row("address".tr, detail.addressLine!),
        if ((detail.houseNumber ?? '').isNotEmpty)
          _row("house_number".tr, detail.houseNumber!),
        if ((detail.landmark ?? '').isNotEmpty)
          _row("landmark".tr, detail.landmark!),
        if ((detail.zoneName ?? '').isNotEmpty)
          _row("zone".tr, detail.zoneName!),
        if ((detail.areaName ?? '').isNotEmpty)
          _row("area".tr, detail.areaName!),
        if ((detail.pincode ?? '').isNotEmpty)
          _row("pincode".tr, detail.pincode!),
        // if (hasLocation)
        // Align(
        //   alignment: Alignment.centerLeft,
        //   child: TextButton.icon(
        //     onPressed: () => _openMap(detail),
        //     icon: const Icon(Icons.map_outlined, size: 16),
        //     label: Text("open_in_maps".tr),
        //   ),
        // ),
      ],
    );
  }

  Widget _moneyCard(TechnicianJobDetailModel detail) {
    return _section(
      icon: Icons.payments_outlined,
      title: "payment_details".tr,
      children: [
        if (detail.originalAmount != null &&
            detail.originalAmount! > detail.amount)
          _rowWidget(
            "original_amount".tr,
            RiyalAmount(
              detail.originalAmount!.toStringAsFixed(2),
              textStyle: const TextStyle(fontSize: 13),
            ),
          ),
        if (detail.discountAmount != null && detail.discountAmount! > 0)
          _rowWidget(
            "discount".tr,
            RiyalAmount(
              "-${detail.discountAmount!.toStringAsFixed(2)}",
              textStyle: const TextStyle(
                fontSize: 13,
                color: AppColors.textGreenLight,
              ),
              symbolColor: AppColors.textGreenLight,
            ),
          ),
        if ((detail.couponCode ?? '').isNotEmpty)
          _row("coupon_code".tr, detail.couponCode!),
        _rowWidget(
          "total_amount".tr,
          RiyalAmount(
            detail.amount.toStringAsFixed(2),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if ((detail.paymentStatus ?? '').isNotEmpty)
          _row("payment_status".tr, detail.paymentStatus!),
        if ((detail.paymentMethod ?? '').isNotEmpty)
          _row("payment_method".tr, detail.paymentMethod!),
        if ((detail.refundStatus ?? '').isNotEmpty)
          _row("refund_status".tr, detail.refundStatus!),
        if (detail.refundAmount != null && detail.refundAmount! > 0)
          _rowWidget(
            "refund_amount".tr,
            RiyalAmount(
              detail.refundAmount!.toStringAsFixed(2),
              textStyle: const TextStyle(fontSize: 13),
            ),
          ),
      ],
    );
  }

  Widget _cancellationCard(TechnicianJobDetailModel detail) {
    return _section(
      icon: Icons.cancel_outlined,
      title: "cancellation_details".tr,
      children: [
        if ((detail.cancellationStatus ?? '').isNotEmpty)
          _row("cancellation_status".tr, detail.cancellationStatus!),
        if ((detail.cancellationReason ?? '').isNotEmpty)
          _row("cancellation_reason".tr, detail.cancellationReason!),
        if ((detail.cancellationNotes ?? '').isNotEmpty)
          _row("cancellation_notes".tr, detail.cancellationNotes!),
      ],
    );
  }

  Widget _reviewCard(TechnicianReviewModel review) {
    return _section(
      icon: Icons.star_outline,
      title: "customer_review".tr,
      children: [
        Row(
          children: List.generate(
            5,
            (index) => Icon(
              index < review.rating ? Icons.star : Icons.star_border,
              size: 18,
              color: const Color(0xFFF59E0B),
            ),
          ),
        ),
        if ((review.comment ?? '').isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            review.comment!,
            style: const TextStyle(fontSize: 13, color: Colors.black87),
          ),
        ],
      ],
    );
  }

  Widget _mediaCard(TechnicianJobDetailModel detail) {
    final before = detail.beforeImages;
    final after = detail.afterImages;
    final videos = detail.videos;

    return _section(
      icon: Icons.photo_library_outlined,
      title: "job_media".tr,
      children: [
        if (before.isEmpty && after.isEmpty && videos.isEmpty)
          Text(
            "no_media".tr,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textLightGrayLight,
            ),
          ),
        if (before.isNotEmpty) _mediaGroup("before_images".tr, before),
        if (after.isNotEmpty) _mediaGroup("after_images".tr, after),
        if (videos.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            "videos".tr,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          ...videos.map(
            (video) => InkWell(
              onTap: () => _openUrl(_absoluteUrl(video.url)),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    const Icon(
                      Icons.play_circle_outline,
                      size: 18,
                      color: AppColors.secondaryLight,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "${"play_video".tr} (${video.type})",
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.secondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _mediaGroup(String title, List<TechnicianMediaModel> items) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$title (${items.length})",
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: items
                .map(
                  (media) => GestureDetector(
                    onTap: () => _openUrl(_absoluteUrl(media.url)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: CachedNetworkImage(
                        imageUrl: _absoluteUrl(media.url),
                        width: 92,
                        height: 92,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          width: 92,
                          height: 92,
                          color: const Color(0xFFF3F4F6),
                          child: const Center(
                            child: SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          width: 92,
                          height: 92,
                          color: const Color(0xFFF3F4F6),
                          child: const Icon(
                            Icons.broken_image_outlined,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Small building blocks
  // -------------------------------------------------------------------------

  Widget _section({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    if (children.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: AppColors.secondaryLight),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _row(
    String label,
    String value, {
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    return _rowWidget(
      label,
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 13, color: Colors.black87),
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 6), trailing],
        ],
      ),
      onTap: onTap,
    );
  }

  Widget _rowWidget(String label, Widget value, {VoidCallback? onTap}) {
    final row = Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textLightGrayLight,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            flex: 6,
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: value,
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return row;
    return InkWell(onTap: onTap, child: row);
  }

  BoxDecoration get _cardDecoration => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 4)),
        ],
      );

  // -------------------------------------------------------------------------
  // Actions
  // -------------------------------------------------------------------------

  /// Opens the call sheet for the customer (Call / WhatsApp / Copy).
  Future<void> _call(String phone) async {
    await showContactActions(
      phone: phone,
      name: controller.detail.value?.customerName,
    );
  }

  Future<void> _openUrl(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Future<void> _openMap(TechnicianJobDetailModel detail) async {
    final hasCoordinates = detail.latitude != null && detail.longitude != null;
    final query = hasCoordinates
        ? "${detail.latitude},${detail.longitude}"
        : Uri.encodeComponent(detail.addressLine ?? '');
    await _openUrl("https://www.google.com/maps/search/?api=1&query=$query");
  }

  /// `/uploads/bookings/x.jpg` -> `http://host:3000/uploads/bookings/x.jpg`.
  ///
  /// Old rows may contain Windows separators (`\uploads\bookings\x.jpg`), so
  /// they are normalised before the origin is prepended.
  String _absoluteUrl(String url) {
    final normalized = url.replaceAll('\\', '/');
    if (normalized.startsWith('http://') || normalized.startsWith('https://')) {
      return normalized;
    }

    const base = Environment.baseUrl; // e.g. http://host:3000/api
    final apiIndex = base.indexOf('/api');
    final origin = apiIndex > 0 ? base.substring(0, apiIndex) : base;

    return '$origin${normalized.startsWith('/') ? '' : '/'}$normalized';
  }
}
