import 'package:get/get.dart';
import 'package:car_wash_partner/app/controllers/technicians/technician_list_controller.dart';

class TechnicianListBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TechnicianListController>(() => TechnicianListController());
  }
}
