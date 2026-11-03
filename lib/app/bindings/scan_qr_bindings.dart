import 'package:get/get.dart';
import 'package:car_wash_partner/app/controllers/scan_qr_controller.dart';

class ScanQrBindings extends Bindings {
  @override
  void dependencies() {
    // A leftover controller would keep scanned == true, so the camera would
    // silently ignore every new QR code.
    if (Get.isRegistered<ScanQrController>()) {
      Get.delete<ScanQrController>(force: true);
    }

    Get.lazyPut<ScanQrController>(() => ScanQrController());
  }
}
