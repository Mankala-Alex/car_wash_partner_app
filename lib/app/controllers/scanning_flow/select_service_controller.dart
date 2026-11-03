// import 'package:get/get.dart';
// import 'package:car_wash_partner/app/models/profile/all_services_model.dart';
// import 'package:car_wash_partner/app/repositories/profile/profile_repostory.dart';
// import '../../helpers/shared_preferences.dart';

// class SelectServiceController extends GetxController {
//   final ProfileRepository repository = ProfileRepository();

//   var services = <AllServicesModel>[].obs;
//   var isLoading = false.obs;

//   // 🔥 selected service
//   final selectedService = Rxn<AllServicesModel>();

//   late String partnerId;
//   late String couponCode;

//   final int discountPercent = 50;

//   @override
//   void onInit() {
//     super.onInit();
//     couponCode = Get.arguments?['coupon_code'] ?? "";
//     loadPartnerId();
//   }

//   Future<void> loadPartnerId() async {
//     partnerId = await SharedPrefsHelper.getString("partnerId") ?? "";
//     if (partnerId.isNotEmpty) {
//       fetchServices();
//     }
//   }

//   Future<void> fetchServices() async {
//     try {
//       isLoading.value = true;
//       final resp = await repository.getPartnerServices(partnerId);
//       final List list = resp.data['data'];
//       services.value = list.map((e) => AllServicesModel.fromJson(e)).toList();
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   // ================= SELECTION =================
//   void selectService(AllServicesModel service) {
//     selectedService.value = service;
//   }

//   // ================= PRICE CALCULATIONS =================
//   double get originalPrice {
//     return selectedService.value?.price ?? 0.0;
//   }

//   double get totalAfterDiscount {
//     if (selectedService.value == null) return 0.0;
//     return originalPrice * (1 - discountPercent / 100);
//   }
// }

import 'package:get/get.dart';
import 'package:car_wash_partner/app/models/profile/all_services_model.dart';
import 'package:car_wash_partner/app/repositories/profile/profile_repostory.dart';
import '../../helpers/shared_preferences.dart';

class SelectServiceController extends GetxController {
  final ProfileRepository repository = ProfileRepository();

  var services = <AllServicesModel>[].obs;
  var isLoading = false.obs;

  final selectedService = Rxn<AllServicesModel>();

  late String partnerId;
  late String couponCode;

  // Use the actual discount percentage from the coupon.
  late int discountPercent;

  // Extra data carried from the scanned coupon all the way to the
  // confirmation screen (ticket, customer and vehicle details).
  String bookingCode = "";
  String customerName = "";
  String customerPhone = "";
  String vehicleName = "";
  String vehicleNumber = "";

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;

    couponCode = args?['coupon_code'] ?? '';

    discountPercent = int.tryParse(
          args?['discount_percent']?.toString() ?? '',
        ) ??
        0;

    // Keep discount within a valid range.
    discountPercent = discountPercent.clamp(0, 100);

    bookingCode = (args?['booking_code'] ?? '').toString();
    customerName = (args?['customer_name'] ?? '').toString();
    customerPhone = (args?['customer_phone'] ?? '').toString();
    vehicleName = (args?['vehicle_name'] ?? '').toString();
    vehicleNumber = (args?['vehicle_number'] ?? '').toString();

    loadPartnerId();
  }

  Future<void> loadPartnerId() async {
    partnerId = await SharedPrefsHelper.getString("partnerId");

    if (partnerId.isNotEmpty) {
      fetchServices();
    }
  }

  Future<void> fetchServices() async {
    try {
      isLoading.value = true;

      final resp = await repository.getPartnerServices(partnerId);

      final List list = resp.data['data'];

      services.value = list.map((e) => AllServicesModel.fromJson(e)).toList();
    } finally {
      isLoading.value = false;
    }
  }

  // ================= SELECTION =================

  void selectService(AllServicesModel service) {
    selectedService.value = service;
  }

  // ================= PRICE CALCULATIONS =================

  double get originalPrice {
    return selectedService.value?.price ?? 0.0;
  }

  double get totalAfterDiscount {
    if (selectedService.value == null) return 0.0;

    return originalPrice * (1 - discountPercent / 100);
  }
}
