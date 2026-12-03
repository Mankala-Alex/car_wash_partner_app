import 'package:get/get.dart';
import 'package:car_wash_partner/app/controllers/technicians/technician_details_controller.dart';

class TechnicianDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TechnicianDetailsController>(
      () => TechnicianDetailsController(),
    );
  }
}
