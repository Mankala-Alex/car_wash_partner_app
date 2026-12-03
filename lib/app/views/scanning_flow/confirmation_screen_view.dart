import 'package:car_wash_partner/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:car_wash_partner/app/controllers/scanning_flow/confirmation_screen_controller.dart';
import 'package:car_wash_partner/app/custome_widgets/riyal_amount.dart';
import 'package:car_wash_partner/app/routes/app_routes.dart';

class ConfirmationScreenView extends GetView<ConfirmationScreenController> {
  const ConfirmationScreenView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(0xfff8f8f8),
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text(
            "service_confirmation".tr,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w700,
            ),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // ---------------- SUCCESS ICON ----------------
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 120,
                ),
              ),

              const SizedBox(height: 20),

              Text(
                "service_completed".tr,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                "transaction_success".tr,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 15,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                "ticket_no".trParams({"ticket": controller.ticketNumber}),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 30),

              // ---------------- CUSTOMER CARD ----------------
              _infoCard(
                title: "customer_details".tr,
                name: controller.customerName,
                icon: Icons.person,
                iconColor: Colors.blue,
              ),

              const SizedBox(height: 14),

              // ---------------- VEHICLE CARD ----------------
              _infoCard(
                title: "vehicle_info".tr,
                name: controller.vehicleInfo,
                subtitle: controller.vehicleNumber.isEmpty
                    ? null
                    : controller.vehicleNumber,
                icon: Icons.directions_car,
                iconColor: Colors.orange,
              ),

              const SizedBox(height: 25),

              // ---------------- ORDER SUMMARY ----------------
              _summaryCard(),

              const SizedBox(height: 30),

              // ---------------- RETURN BUTTON ----------------

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    // Clear the finished scan flow so its controllers cannot be
                    // reused by the next scanned coupon.
                    Get.offAllNamed(Routes.dashboard);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondaryLight,
                  ),
                  child: Text(
                    "cash_collected".tr,
                    style: const TextStyle(
                      fontSize: 17,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------
  // CUSTOMER & VEHICLE CARD
  // ---------------------------------------------------------
  Widget _infoCard({
    required String title,
    required String name,
    String? subtitle,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: iconColor.withValues(alpha: 0.15),
            child: Icon(icon, color: iconColor, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------
  // ORDER SUMMARY CARD
  // ---------------------------------------------------------
  Widget _summaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "order_summary".tr,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  controller.isPaid ? "paid".tr : "pending".tr,
                  style: TextStyle(
                    color: controller.isPaid ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              )
            ],
          ),

          const SizedBox(height: 18),

          // ---------------- SERVICE + DISCOUNT + TOTAL ----------------
          _summaryRow(
            controller.serviceName,
            controller.money(controller.originalAmount),
          ),

          if (controller.hasDiscount) ...[
            const SizedBox(height: 12),
            _summaryRow(
              controller.discountPercent > 0
                  ? "${'discount_applied'.tr} (${controller.discountPercent}%)"
                  : "discount_applied".tr,
              "-${controller.money(controller.discountAmount)}",
              color: Colors.green,
            ),
          ],

          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 14),

          // ---------------- TOTAL ----------------
          _summaryRow(
            "total_amount".tr,
            controller.money(controller.finalAmount),
            bold: true,
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String price, {
    Color? color,
    bool bold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: TextStyle(fontSize: 15, color: color ?? Colors.black87),
          ),
        ),
        const SizedBox(width: 12),
        RiyalAmount(
          price,
          textStyle: TextStyle(
            fontSize: bold ? 16 : 15,
            color: color ?? Colors.black,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
