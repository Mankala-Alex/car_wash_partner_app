import 'package:get/get.dart';
import 'package:car_wash_partner/app/helpers/api_error_helper.dart';
import 'package:car_wash_partner/app/helpers/flutter_toast.dart';
import 'package:car_wash_partner/app/helpers/loading_time.dart';
import 'package:car_wash_partner/app/models/technician/technician_model.dart';
import 'package:car_wash_partner/app/repositories/technicians/technician_repository.dart';
import 'package:dio/dio.dart';

/// "My Technicians" list shown from the partner's profile tab.
class TechnicianListController extends GetxController {
  final TechnicianRepository repository = TechnicianRepository();

  var isLoading = false.obs;
  var technicians = <TechnicianModel>[].obs;

  /// Technicians waiting for the admin to approve them (used for the badge).
  int get pendingCount => technicians.where((t) => t.isPending).length;

  @override
  void onInit() {
    super.onInit();
    fetchTechnicians();
  }

  Future<void> fetchTechnicians() async {
    // Keep the full-screen loader up for at least 2 s even when the API answers
    // instantly, otherwise it only flashes for a few frames.
    final stopwatch = Stopwatch()..start();

    try {
      isLoading.value = true;

      final response = await repository.getTechnicians();
      final data = response.data;
      final List list = (data is Map ? data['technicians'] : null) ?? [];

      technicians.value = list
          .map((e) => TechnicianModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      errorToast(apiErrorMessage(e, "failed_to_load_technicians".tr));
    } catch (_) {
      errorToast("failed_to_load_technicians".tr);
    } finally {
      await awaitMinimumLoaderTime(stopwatch);
      isLoading.value = false;
    }
  }

  /// Deletes one of the partner's technicians (the admin sees it disappear too).
  Future<bool> deleteTechnician(String technicianId) async {
    try {
      await repository.deleteTechnician(technicianId);
      technicians.removeWhere((t) => t.id == technicianId);
      successToast("technician_deleted".tr);
      return true;
    } on DioException catch (e) {
      errorToast(apiErrorMessage(e, "failed_to_delete_technician".tr));
      return false;
    } catch (_) {
      errorToast("failed_to_delete_technician".tr);
      return false;
    }
  }
}
