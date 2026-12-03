import 'package:get/get.dart';
import 'package:car_wash_partner/app/helpers/api_error_helper.dart';
import 'package:car_wash_partner/app/helpers/flutter_toast.dart';
import 'package:car_wash_partner/app/helpers/loading_time.dart';
import 'package:car_wash_partner/app/models/technician/technician_activity_model.dart';
import 'package:car_wash_partner/app/models/technician/technician_model.dart';
import 'package:car_wash_partner/app/repositories/technicians/technician_repository.dart';
import 'package:car_wash_partner/app/routes/app_routes.dart';
import 'package:dio/dio.dart';

/// "Technician details" — opened by tapping a card in "My Technicians".
///
/// Shows the technician's profile AND his whole work history:
///   * counters (total / accepted / completed / in progress / cancelled / rejected)
///   * the paged list of jobs behind those counters
///   * tapping a job opens its full details (customer, address, money, photos).
class TechnicianDetailsController extends GetxController {
  final TechnicianRepository repository = TechnicianRepository();

  static const int pageSize = 20;

  /// Order of the filter chips.
  static const List<String> filterKeys = [
    "all",
    "accepted",
    "completed",
    "in_progress",
    "cancelled",
    "rejected",
  ];

  var technician = Rxn<TechnicianModel>();
  var stats = TechnicianStats.empty.obs;

  /// What he is doing RIGHT NOW: free / assigned / at customer / washing.
  var currentStatus = Rxn<TechnicianCurrentStatus>();

  var jobs = <TechnicianJobModel>[].obs;
  var selectedFilter = "all".obs;

  /// First load (full-screen branded loader).
  var isLoading = false.obs;

  /// Filter change on an already loaded screen.
  var isLoadingJobs = false.obs;
  var isLoadingMore = false.obs;
  var hasMore = false.obs;

  String technicianId = "";
  int _page = 1;

  bool get isArabic => Get.locale?.languageCode == 'ar';

  @override
  void onInit() {
    super.onInit();

    // The previous screen passes the whole model, but a plain id also works
    // (deep link / push notification).
    final args = Get.arguments;
    if (args is TechnicianModel) {
      technician.value = args;
      technicianId = args.id;
      // The list already knows the live status, so the screen can show it
      // immediately instead of waiting for the summary request.
      if (args.currentStatus != null) currentStatus.value = args.currentStatus;
    } else if (args is Map) {
      technicianId = (args['id'] ?? args['technician_id'] ?? '').toString();
      final passed = args['technician'];
      if (passed is TechnicianModel) technician.value = passed;
    }

    if (technicianId.isNotEmpty) {
      loadEverything();
    }
  }

  /// Label of one filter chip (translated).
  String filterLabel(String key) {
    switch (key) {
      case "accepted":
        return "filter_accepted".tr;
      case "completed":
        return "filter_completed".tr;
      case "in_progress":
        return "filter_in_progress".tr;
      case "cancelled":
        return "filter_cancelled".tr;
      case "rejected":
        return "filter_rejected".tr;
      default:
        return "filter_all".tr;
    }
  }

  /// Number shown next to a filter chip.
  int countFor(String key) {
    final value = stats.value;
    switch (key) {
      case "accepted":
        return value.accepted;
      case "completed":
        return value.completed;
      case "in_progress":
        return value.inProgress;
      case "cancelled":
        return value.cancelled;
      case "rejected":
        return value.rejected;
      default:
        return value.total;
    }
  }

  /// Profile + counters + first page of jobs.
  Future<void> loadEverything() async {
    final stopwatch = Stopwatch()..start();
    isLoading.value = true;
    try {
      await Future.wait([fetchSummary(), fetchJobs(reset: true)]);
    } finally {
      await awaitMinimumLoaderTime(stopwatch);
      isLoading.value = false;
    }
  }

  /// Pull-to-refresh: no minimum spinner time, the indicator does the job.
  /// (Named `refreshAll` because `refresh()` is inherited from GetX.)
  Future<void> refreshAll() async {
    await Future.wait([fetchSummary(), fetchJobs(reset: true)]);
  }

  Future<void> fetchSummary() async {
    try {
      final response = await repository.getTechnicianSummary(technicianId);
      final data = response.data is Map
          ? Map<String, dynamic>.from(response.data as Map)
          : <String, dynamic>{};

      if (data['technician'] is Map) {
        technician.value = TechnicianModel.fromJson(
          Map<String, dynamic>.from(data['technician'] as Map),
        );
      }
      if (data['stats'] is Map) {
        stats.value = TechnicianStats.fromJson(
          Map<String, dynamic>.from(data['stats'] as Map),
        );
      }
      if (data['current_status'] is Map) {
        currentStatus.value = TechnicianCurrentStatus.fromJson(
          Map<String, dynamic>.from(data['current_status'] as Map),
        );
      }
    } on DioException catch (e) {
      errorToast(apiErrorMessage(e, "failed_to_load_technician_details".tr));
    } catch (_) {
      errorToast("failed_to_load_technician_details".tr);
    }
  }

  /// Loads one page of jobs for [selectedFilter].
  Future<void> fetchJobs({required bool reset}) async {
    if (!reset && (isLoadingMore.value || !hasMore.value)) return;

    if (reset) {
      _page = 1;
      hasMore.value = false;
      isLoadingJobs.value = true;
    } else {
      isLoadingMore.value = true;
    }

    try {
      final response = await repository.getTechnicianJobs(
        technicianId,
        status: selectedFilter.value,
        page: _page,
        limit: pageSize,
      );
      final data = response.data is Map
          ? Map<String, dynamic>.from(response.data as Map)
          : <String, dynamic>{};

      final list = (data['jobs'] as List?) ?? const [];
      final mapped = list
          .whereType<Map>()
          .map(
            (item) =>
                TechnicianJobModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();

      if (reset) {
        jobs.value = mapped;
      } else {
        jobs.addAll(mapped);
      }

      hasMore.value = data['has_more'] == true;
    } on DioException catch (e) {
      errorToast(apiErrorMessage(e, "failed_to_load_technician_jobs".tr));
      // A failed "load more" must not eat the page number.
      if (!reset) _page -= 1;
    } catch (_) {
      errorToast("failed_to_load_technician_jobs".tr);
      if (!reset) _page -= 1;
    } finally {
      isLoadingJobs.value = false;
      isLoadingMore.value = false;
    }
  }

  Future<void> selectFilter(String key) async {
    if (selectedFilter.value == key) return;
    selectedFilter.value = key;
    await fetchJobs(reset: true);
  }

  Future<void> loadMore() async {
    if (!hasMore.value || isLoadingMore.value || isLoadingJobs.value) return;
    _page += 1;
    await fetchJobs(reset: false);
  }

  /// Opens the full details of one job.
  void openJob(TechnicianJobModel job) {
    openJobById(job.id);
  }

  /// Opens one job by id — used by the job list and by the "current job" card.
  void openJobById(String bookingId) {
    if (bookingId.isEmpty) return;

    Get.toNamed(
      Routes.technicianJobDetails,
      arguments: {
        'technician_id': technicianId,
        'booking_id': bookingId,
        'technician_name': technician.value?.fullName,
      },
    );
  }
}
