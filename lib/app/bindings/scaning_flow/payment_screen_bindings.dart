import 'package:get/get.dart';
import 'package:car_wash_partner/app/controllers/scanning_flow/payment_screen_controller.dart';

class PaymentScreenBindings extends Bindings {
  @override
  void dependencies() {
    // Fresh instance per wash, otherwise the old coupon/service amounts are
    // reused and the wrong coupon code gets redeemed.
    if (Get.isRegistered<PaymentScreenController>()) {
      Get.delete<PaymentScreenController>(force: true);
    }

    Get.lazyPut<PaymentScreenController>(() => PaymentScreenController());
  }
}
