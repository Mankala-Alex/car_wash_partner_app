import 'package:get/get.dart';
import 'package:car_wash_partner/app/controllers/technicians/technician_job_details_controller.dart';

class TechnicianJobDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TechnicianJobDetailsController>(
      () => TechnicianJobDetailsController(),
    );
  }
}
