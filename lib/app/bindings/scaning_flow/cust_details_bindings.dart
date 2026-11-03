import 'package:get/get.dart';
import 'package:car_wash_partner/app/controllers/scanning_flow/cust_details_controller.dart';

class CustDetailsBindings extends Bindings {
  @override
  void dependencies() {
    // This screen is opened again for every scanned coupon, but the previous
    // instance can still be registered (the flow keeps routes like this one in
    // the stack). Get.lazyPut would then return the OLD controller, so the
    // screen would show the previously scanned coupon (e.g. 100% instead of
    // 50%). Always drop the old instance so onInit() re-reads Get.arguments.
    if (Get.isRegistered<CustDetailsController>()) {
      Get.delete<CustDetailsController>(force: true);
    }

    Get.lazyPut<CustDetailsController>(() => CustDetailsController());
  }
}
