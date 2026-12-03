import 'package:get/get.dart';

class CustDetailsController extends GetxController {
  Map<String, dynamic>? data;

  // 🔴 ADD THIS
  late String couponCode;

  late String customerName;
  late String customerPhone;
  late String customerEmail;

  late String vehicleName;
  late String licensePlate;

  // Plain (non-late) defaults: if the payload is missing a field the screen
  // still renders instead of throwing a LateInitializationError.
  int discountPercent = 0;
  String couponStatus = "";
  String bookingCode = "";

  /// "Partner eligible services": the services this coupon may be applied to.
  /// Empty = any service the partner offers.
  List<Map<String, dynamic>> partnerEligibleServices = [];

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;

    if (args == null || args is! Map<String, dynamic>) {
      Get.back();
      return;
    }

    data = args;

    // COUPON — always taken from the payload fetched for THIS coupon code,
    // never from a previous scan.
    final coupon = data!['coupon'] as Map<String, dynamic>? ?? const {};

    couponCode = (coupon['coupon_code'] ?? '').toString();
    discountPercent = _toInt(coupon['discount_percent']);
    couponStatus = (coupon['status'] ?? '').toString();
    bookingCode = (coupon['booking_code'] ?? '').toString();

    final usable = data!['partner_eligible_services'];
    if (usable is List) {
      partnerEligibleServices = usable
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    // CUSTOMER
    final customer = data!['customer'] as Map<String, dynamic>? ?? const {};

    customerName = (customer['name'] ?? "N/A").toString();
    customerPhone = (customer['phone'] ?? "N/A").toString();
    customerEmail = (customer['email'] ?? "N/A").toString();

    // VEHICLE
    final vehicle = data!['vehicle'] as Map<String, dynamic>?;

    if (vehicle != null) {
      vehicleName = "${vehicle['make'] ?? ''} ${vehicle['model'] ?? ''}".trim();
      licensePlate = (vehicle['number'] ?? "N/A").toString();
    } else {
      vehicleName = "Not available";
      licensePlate = "Not available";
    }
  }

  /// The API may send the percentage as a number or as a string.
  int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toInt().clamp(0, 100);
    return (int.tryParse(value.toString()) ?? 0).clamp(0, 100);
  }
}
