import 'package:get/get.dart';
import 'package:car_wash_partner/app/controllers/scanning_flow/confirmation_screen_controller.dart';

class ConfirmationScreenBindings extends Bindings {
  @override
  void dependencies() {
    if (Get.isRegistered<ConfirmationScreenController>()) {
      Get.delete<ConfirmationScreenController>(force: true);
    }

    Get.lazyPut<ConfirmationScreenController>(
        () => ConfirmationScreenController());
  }
}
