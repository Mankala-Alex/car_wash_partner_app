import 'package:get/get.dart';
import 'package:car_wash_partner/app/helpers/partner_profile_prefs.dart';
import 'package:car_wash_partner/app/helpers/secure_store.dart';
import 'package:car_wash_partner/app/helpers/shared_preferences.dart';
import 'package:car_wash_partner/app/models/dashboard/partner_service_history_model.dart';
import 'package:car_wash_partner/app/models/profile/partner_profile_model.dart';
import 'package:car_wash_partner/app/repositories/auth/auth_repository.dart';
import 'package:car_wash_partner/app/repositories/profile/profile_repostory.dart';
import 'package:car_wash_partner/app/repositories/scanning_qr_code/scanning_repository.dart';
import 'package:car_wash_partner/app/routes/app_routes.dart';

class DashboardController extends GetxController {
  var selectedIndex = 0.obs;

  final ScanningRepository repository = ScanningRepository();
  final AuthRepository _authRepo = AuthRepository();
  final ProfileRepository _profileRepository = ProfileRepository();
  var historyList = <PartnerServiceHistoryModel>[].obs;
  var filteredHistoryList = <PartnerServiceHistoryModel>[].obs;
  var isHistoryLoading = false.obs;
  var isFilterLoading = false.obs;

  // 🔥 Month / Year filter state (month 0 = All months)
  var selectedMonth = 0.obs;
  var selectedYear = DateTime.now().year.obs;

  // 🔥 Animation variable for QR tap
  var qrScale = 1.0.obs;

  void updateIndex(int index) {
    selectedIndex.value = index;
  }

  // 🔥 Animation + Navigation
  void onQrTap() async {
    qrScale.value = 0.92; // shrink
    await Future.delayed(const Duration(milliseconds: 120));
    qrScale.value = 1.0; // back to normal
    await Future.delayed(const Duration(milliseconds: 80));

    // Now open camera page
    Get.toNamed(Routes.scanQr);
  }

  //history screen

  //profile screen

  // 🔹 Partner info
  var companyName = "".obs;
  var partnerCode = "".obs;
  //var status = "".obs;
  var ownerName = "".obs;
  var partnerStatus = "".obs;
  var city = "".obs;
  var country = "".obs;

  @override
  void onInit() {
    super.onInit();
    loadPartnerProfile();
    fetchPartnerHistory();
  }

  Future<void> loadPartnerProfile() async {
    // 1️⃣ Cached values first (instant render / offline).
    _applyPartnerProfile(await PartnerProfilePrefs.load());

    // 2️⃣ Fresh data from `GET /partners/me`.
    try {
      final json = await _profileRepository.getPartnerProfile();

      if (json != null) {
        final profile = PartnerProfileModel.fromJson(json);

        _applyPartnerProfile(profile);
        await PartnerProfilePrefs.save(profile);
      }
    } catch (_) {
      // Keep the cached values when the call fails.
    }
  }

  void _applyPartnerProfile(PartnerProfileModel profile) {
    companyName.value = profile.companyName;
    partnerCode.value = profile.partnerCode;
    ownerName.value = profile.ownerName;
    partnerStatus.value = profile.statusLabel;
    city.value = profile.city;
    country.value = profile.country;
  }

  Future<void> fetchPartnerHistory({
    int? month,
    int? year,
    bool silent = false,
  }) async {
    final isFilter = month != null && year != null;

    // 🔄 On pull-to-refresh the RefreshIndicator already shows the loader,
    // so we keep the current content visible (no skeleton / spinner swap).
    if (!silent) {
      if (isFilter) {
        isFilterLoading.value = true;
      } else {
        isHistoryLoading.value = true;
      }
    }

    try {
      final partnerId = await SharedPrefsHelper.getString("partnerId");
      if (partnerId.isEmpty) return;

      final resp = await repository.getPartnerHistory(
        partnerId,
        month: month,
        year: year,
      );

      final List list = resp.data['data'];

      final data =
          list.map((e) => PartnerServiceHistoryModel.fromJson(e)).toList();

      if (isFilter) {
        filteredHistoryList.value = data;
      } else {
        historyList.value = data;
        filteredHistoryList.value = data; // 🔥 initialize filtered list
      }
    } catch (e) {
      print("❌ History fetch error: $e");
    } finally {
      if (!silent) {
        if (isFilter) {
          isFilterLoading.value = false;
        } else {
          isHistoryLoading.value = false;
        }
      }
    }
  }

  // 🔄 Pull-to-refresh — reloads the history (and the previous service card)
  // for the currently selected month / year filter. The returned future
  // completes when the request is done so RefreshIndicator hides its loader.
  Future<void> refreshHistory() async {
    await fetchPartnerHistory(
      month: selectedMonth.value == 0 ? null : selectedMonth.value,
      year: selectedMonth.value == 0 ? null : selectedYear.value,
      silent: true,
    );
  }

  // 🔥 Called when month / year filter changes
  Future<void> applyMonthYearFilter(int month, int year) async {
    selectedMonth.value = month;
    selectedYear.value = year;

    // month 0 = All → fetch everything without filters
    await fetchPartnerHistory(
      month: month == 0 ? null : month,
      year: month == 0 ? null : year,
    );
  }

// 🔥 Total Admin Payable (reactive) — based on the currently shown list
  double get totalAdminPayable {
    return filteredHistoryList.fold(
      0.0,
      (sum, item) => sum + item.adminPayable,
    );
  }

  // 🔥 Admin Paid amount — sum of admin payable where payment is PAID
  double get totalAdminPaid {
    return filteredHistoryList
        .where((item) => item.paymentStatus.toUpperCase() == "PAID")
        .fold(0.0, (sum, item) => sum + item.adminPayable);
  }

  Future<void> logout() async {
    try {
      // 1️⃣ Call logout API
      await _authRepo.partnerLogout();
    } catch (e) {
      // API failure should NOT block logout
      print("Logout API error: $e");
    } finally {
      // 2️⃣ Clear local data ALWAYS
      // The JWT lives in secure storage (not SharedPreferences), so it has to
      // be removed explicitly — otherwise the splash screen would auto-login.
      try {
        await FlutterSecureStore().deleteAllData();
      } catch (e) {
        print("Secure storage wipe error: $e");
      }

      await SharedPrefsHelper.clearAll();

      // 3️⃣ Reset GetX state
      Get.deleteAll(force: true);

      // 4️⃣ Navigate to login
      Get.offAllNamed(Routes.login);
    }
  }
}
