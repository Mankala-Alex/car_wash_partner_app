import 'package:car_wash_partner/app/controllers/location/location_picker_controller.dart';
import 'package:get/get.dart';

class LocationPickerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LocationPickerController>(
      () => LocationPickerController(),
      fenix: true,
    );
  }
}
