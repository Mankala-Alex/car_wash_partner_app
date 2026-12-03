import 'package:get/get.dart';

class ConfirmationScreenController extends GetxController {
  String serviceName = "N/A";
  double originalAmount = 0.0;
  double finalAmount = 0.0;
  String couponCode = "";
  String bookingCode = "";
  String customerName = "N/A";
  String vehicleInfo = "N/A";
  String vehicleNumber = "";
  String paymentStatus = "PAID";
  int discountPercent = 0;
  String redeemedAt = "";

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;

    if (args is! Map) {
      return;
    }

    final service = args['service'];

    serviceName =
        (args['service_name'] ?? service?.serviceName ?? "N/A").toString();
    originalAmount = _toDouble(args['original_amount']);
    finalAmount = _toDouble(args['final_amount']);
    couponCode = (args['coupon_code'] ?? '').toString();
    bookingCode = (args['booking_code'] ?? '').toString();
    customerName = (args['customer_name'] ?? "N/A").toString();
    vehicleInfo = (args['vehicle_info'] ?? "N/A").toString();
    vehicleNumber = (args['vehicle_number'] ?? '').toString();
    paymentStatus = (args['payment_status'] ?? "PAID").toString();
    redeemedAt = (args['redeemed_at'] ?? '').toString();

    discountPercent = _toInt(args['discount_percent']);

    // Fallback: derive the percentage from the amounts when it was not
    // forwarded through the flow.
    if (discountPercent == 0 &&
        originalAmount > 0 &&
        finalAmount < originalAmount) {
      discountPercent =
          (((originalAmount - finalAmount) / originalAmount) * 100).round();
    }
  }

  /// Ticket shown to the customer: booking reference when available,
  /// otherwise the coupon code.
  String get ticketNumber {
    final ticket = bookingCode.isNotEmpty ? bookingCode : couponCode;
    return ticket.isEmpty ? "N/A" : ticket;
  }

  double get discountAmount {
    final diff = originalAmount - finalAmount;
    return diff > 0 ? diff : 0.0;
  }

  bool get hasDiscount => discountAmount > 0.009;

  bool get isPaid => paymentStatus.toUpperCase() != "PENDING";

  /// Amount only, e.g. `25.00` — the Riyal symbol is added by the view.
  String money(double value) => value.toStringAsFixed(2);

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toInt().clamp(0, 100);
    return (int.tryParse(value.toString()) ?? 0).clamp(0, 100);
  }
}
