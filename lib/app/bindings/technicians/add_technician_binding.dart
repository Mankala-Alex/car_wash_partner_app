import 'package:get/get.dart';
import 'package:car_wash_partner/app/controllers/technicians/add_technician_controller.dart';

class AddTechnicianBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<AddTechnicianController>(() => AddTechnicianController());
  }
}
