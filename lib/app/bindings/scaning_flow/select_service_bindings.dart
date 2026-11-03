import 'package:get/get.dart';
import 'package:car_wash_partner/app/controllers/scanning_flow/select_service_controller.dart';

class SelectServiceBindings extends Bindings {
  @override
  void dependencies() {
    // Never reuse the controller of a previous wash: it keeps the old
    // coupon_code / discount_percent from the previously scanned coupon.
    if (Get.isRegistered<SelectServiceController>()) {
      Get.delete<SelectServiceController>(force: true);
    }

    Get.lazyPut<SelectServiceController>(() => SelectServiceController());
  }
}
