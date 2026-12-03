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
import '../../helpers/flutter_toast.dart';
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

  /// "Partner eligible services" of the scanned coupon (catalog service ids).
  /// Empty = the coupon can be used for any service the partner offers.
  final usableServiceIds = <String>[].obs;

  /// Same restriction by name (a partner service may not have a catalog link).
  final usableServiceNames = <String>[].obs;

  // Extra data carried from the scanned coupon all the way to the
  // confirmation screen (ticket, customer and vehicle details).
  String bookingCode = "";
  String customerName = "";
  String customerPhone = "";
  String vehicleName = "";
  String vehicleNumber = "";

  bool get hasCouponRestriction =>
      usableServiceIds.isNotEmpty || usableServiceNames.isNotEmpty;

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;

    couponCode = args?['coupon_code'] ?? '';

    discountPercent =
        int.tryParse(args?['discount_percent']?.toString() ?? '') ?? 0;

    // Keep discount within a valid range.
    discountPercent = discountPercent.clamp(0, 100);

    bookingCode = (args?['booking_code'] ?? '').toString();
    customerName = (args?['customer_name'] ?? '').toString();
    customerPhone = (args?['customer_phone'] ?? '').toString();
    vehicleName = (args?['vehicle_name'] ?? '').toString();
    vehicleNumber = (args?['vehicle_number'] ?? '').toString();

    _readUsableServices(args?['partner_eligible_services']);

    loadPartnerId();
  }

  /// Reads the coupon's "Partner eligible services" from the scan payload.
  void _readUsableServices(dynamic raw) {
    if (raw is! List) return;

    for (final item in raw) {
      if (item is! Map) continue;
      final id = item['service_id']?.toString();
      if (id != null && id.isNotEmpty) usableServiceIds.add(id);
      final name = item['service_name']?.toString();
      if (name != null && name.trim().isNotEmpty) {
        usableServiceNames.add(name.trim().toLowerCase());
      }
    }
  }

  /// Is this partner service covered by the scanned coupon?
  bool isServiceAllowed(AllServicesModel service) {
    if (!hasCouponRestriction) return true;

    final catalogId = service.serviceId;
    if (catalogId != null && usableServiceIds.contains(catalogId)) return true;

    return usableServiceNames.contains(
      service.serviceName.trim().toLowerCase(),
    );
  }

  /// Services the partner can actually bill for this coupon.
  List<AllServicesModel> get allowedServices =>
      services.where(isServiceAllowed).toList();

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

      // If the previously selected service is no longer allowed (data changed
      // after adding a new one), drop the selection.
      final current = selectedService.value;
      if (current != null) {
        final stillThere = services.any((item) => item.id == current.id);
        if (!stillThere || !isServiceAllowed(current)) {
          selectedService.value = null;
        }
      }
    } finally {
      isLoading.value = false;
    }
  }

  // ================= SELECTION =================

  void selectService(AllServicesModel service) {
    if (!isServiceAllowed(service)) {
      errorToast("coupon_service_not_eligible".tr);
      return;
    }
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
