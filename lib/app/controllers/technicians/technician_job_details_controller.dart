import 'package:get/get.dart';
import 'package:car_wash_partner/app/helpers/api_error_helper.dart';
import 'package:car_wash_partner/app/helpers/flutter_toast.dart';
import 'package:car_wash_partner/app/helpers/loading_time.dart';
import 'package:car_wash_partner/app/models/technician/technician_activity_model.dart';
import 'package:car_wash_partner/app/repositories/technicians/technician_repository.dart';
import 'package:dio/dio.dart';

/// Full details of ONE job of a technician.
///
/// Opened from the technician details screen; arguments:
/// ```dart
/// {'technician_id': ..., 'booking_id': ..., 'technician_name': ...}
/// ```
class TechnicianJobDetailsController extends GetxController {
  final TechnicianRepository repository = TechnicianRepository();

  var isLoading = false.obs;
  var detail = Rxn<TechnicianJobDetailModel>();

  String technicianId = "";
  String bookingId = "";
  String technicianName = "";

  bool get isArabic => Get.locale?.languageCode == 'ar';

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;
    if (args is Map) {
      technicianId = (args['technician_id'] ?? '').toString();
      bookingId = (args['booking_id'] ?? '').toString();
      technicianName = (args['technician_name'] ?? '').toString();
    }

    if (technicianId.isNotEmpty && bookingId.isNotEmpty) {
      fetchDetail();
    }
  }

  Future<void> fetchDetail() async {
    final stopwatch = Stopwatch()..start();
    isLoading.value = true;
    try {
      final response = await repository.getTechnicianJobDetail(
        technicianId,
        bookingId,
      );
      final data = response.data is Map
          ? Map<String, dynamic>.from(response.data as Map)
          : <String, dynamic>{};

      if (data['job'] is Map) {
        detail.value = TechnicianJobDetailModel.fromJson(data);
      }
    } on DioException catch (e) {
      errorToast(apiErrorMessage(e, "failed_to_load_job_details".tr));
    } catch (_) {
      errorToast("failed_to_load_job_details".tr);
    } finally {
      await awaitMinimumLoaderTime(stopwatch);
      isLoading.value = false;
    }
  }
}
