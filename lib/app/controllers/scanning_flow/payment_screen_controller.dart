import 'package:get/get.dart';
import 'package:car_wash_partner/app/helpers/coupon_error_helper.dart';
import 'package:car_wash_partner/app/repositories/scanning_qr_code/scanning_repository.dart';
import 'package:car_wash_partner/app/routes/app_routes.dart';
import 'package:car_wash_partner/app/helpers/flutter_toast.dart';
import 'package:car_wash_partner/app/models/profile/all_services_model.dart';
import 'package:car_wash_partner/app/controllers/dashboard/dashboard_controller.dart';

class PaymentScreenController extends GetxController {
  final ScanningRepository repository = ScanningRepository();

  final isLoading = false.obs;

  late String couponCode;
  late String partnerId;
  late AllServicesModel service;
  late double originalAmount;
  late double finalAmount;

  late String vehicleName;
  late String vehicleNumber;

  // Extra fields forwarded to the confirmation screen.
  String bookingCode = "";
  String customerName = "";
  int discountPercent = 0;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments ?? {};

    couponCode = args['coupon_code'] ?? "";
    partnerId = args['partner_id'] ?? "";
    service = args['service'];
    originalAmount = args['original_amount'] ?? 0.0;
    finalAmount = args['final_amount'] ?? 0.0;

    // ✅ NEW
    vehicleName = args['vehicle_name'] ?? "N/A";
    vehicleNumber = args['vehicle_number'] ?? "N/A";

    // Carried through from the scanned coupon so the confirmation screen can
    // show real data instead of placeholders.
    bookingCode = (args['booking_code'] ?? '').toString();
    customerName = (args['customer_name'] ?? '').toString();
    discountPercent = _toInt(args['discount_percent']);

    if (couponCode.isEmpty || partnerId.isEmpty) {
      errorToast("invalid_payment_data".tr);
    }
  }

  int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toInt().clamp(0, 100);
    return (int.tryParse(value.toString()) ?? 0).clamp(0, 100);
  }

  // 🔥 REDEEM HAPPENS HERE
  Future<void> redeemAndContinue() async {
    try {
      isLoading.value = true;

      final resp = await repository.postRedeemCoupon({
        "coupon_code": couponCode,
        "partner_id": partnerId,
        // Catalog service id (`services.id`) when the offering is linked to the
        // admin catalog — that is what the coupon's partner eligible services
        // are compared against. Older rows fall back to the name.
        if ((service.serviceId ?? '').isNotEmpty)
          "service_id": service.serviceId,
        "service_name": service.serviceName,
        "original_amount": originalAmount.toStringAsFixed(2),
        "final_amount": finalAmount.toStringAsFixed(2),
      });

      if (resp.data["success"] != true) {
        errorToast("failed_to_redeem_coupon".tr);
        return;
      }

      successToast("payment_completed".tr);

      final history = resp.data["data"]?["service_history"];

      // 🔥 Refresh the dashboard history immediately after redemption
      try {
        final dashboardController = Get.find<DashboardController>();
        await dashboardController.fetchPartnerHistory();
      } catch (_) {
        // Dashboard controller might not be loaded yet, that's ok
      }

      Get.offNamed(
        Routes.confirmationScreen,
        arguments: {
          "service": service,
          "service_name": history?["service_name"] ?? service.serviceName,
          "original_amount": originalAmount,
          "final_amount": finalAmount,
          "discount_percent": discountPercent,
          "coupon_code": couponCode,
          "booking_code": bookingCode,
          "customer_name": history?["customer_name"] ?? customerName,
          "vehicle_info":
              history?["vehicle_info"] ??
              history?["vehicle_number"] ??
              vehicleName,
          "vehicle_number": vehicleNumber,
          "payment_status": history?["payment_status"] ?? "PAID",
          "redeemed_at": history?["created_at"],
        },
      );
    } catch (e) {
      // Surface the real reason (already redeemed, expired, ...) instead of a
      // generic failure message.
      errorToast(couponErrorMessage(e, fallbackKey: "failed_to_redeem_coupon"));
    } finally {
      isLoading.value = false;
    }
  }
}
