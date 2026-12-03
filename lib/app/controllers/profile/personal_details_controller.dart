import 'package:get/get.dart';
import 'package:car_wash_partner/app/helpers/loading_time.dart';
import 'package:car_wash_partner/app/helpers/partner_profile_prefs.dart';
import 'package:car_wash_partner/app/models/profile/partner_profile_model.dart';
import 'package:car_wash_partner/app/repositories/profile/profile_repostory.dart';

class PersonalDetailsController extends GetxController {
  final ProfileRepository _repository = ProfileRepository();

  var companyName = "".obs;
  var ownerName = "".obs;
  var partnerCode = "".obs;
  var status = "".obs;

  var crNumber = "".obs;
  var phoneNumber = "".obs;
  var email = "".obs;

  var city = "".obs;
  var district = "".obs;
  var country = "".obs;

  var isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    loadDetails();
  }

  Future<void> loadDetails() async {
    // 1️⃣ Render the cached values first so the screen is never empty.
    _apply(await PartnerProfilePrefs.load());

    // 2️⃣ Then refresh from `GET /partners/me`.
    final stopwatch = Stopwatch()..start();
    try {
      isLoading.value = true;

      final json = await _repository.getPartnerProfile();

      if (json != null) {
        final profile = PartnerProfileModel.fromJson(json);

        _apply(profile);
        await PartnerProfilePrefs.save(profile);
      }
    } catch (_) {
      // Offline / server error: the cached values stay on screen.
    } finally {
      // Keep the full-screen loader up for at least 2 s.
      await awaitMinimumLoaderTime(stopwatch);
      isLoading.value = false;
    }
  }

  void _apply(PartnerProfileModel profile) {
    companyName.value = profile.companyName;
    ownerName.value = profile.ownerName;
    partnerCode.value = profile.partnerCode;
    status.value = profile.statusLabel;
    crNumber.value = profile.crNumber;
    phoneNumber.value = profile.phoneNumber;
    email.value = profile.email;
    city.value = profile.city;
    district.value = profile.district;
    country.value = profile.country;
  }
}
