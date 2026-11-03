import 'package:car_wash_partner/app/helpers/shared_preferences.dart';
import 'package:car_wash_partner/app/models/profile/partner_profile_model.dart';

/// Caches the partner profile locally so the profile screens can render
/// instantly (and offline) before `GET /api/partners/me` answers.
class PartnerProfilePrefs {
  static const String ownerName = "partnerOwnerName";
  static const String companyName = "partnerCompanyName";
  static const String partnerCode = "partnerCode";
  static const String crNumber = "partnerCrNumber";
  static const String phoneNumber = "partnerPhoneNumber";
  static const String email = "partnerEmail";
  static const String city = "partnerCity";
  static const String district = "partnerDistrict";
  static const String country = "partnerCountry";
  static const String status = "partnerStatus";

  static Future<void> save(PartnerProfileModel profile) async {
    await SharedPrefsHelper.setString(ownerName, profile.ownerName);
    await SharedPrefsHelper.setString(companyName, profile.companyName);
    await SharedPrefsHelper.setString(partnerCode, profile.partnerCode);
    await SharedPrefsHelper.setString(crNumber, profile.crNumber);
    await SharedPrefsHelper.setString(phoneNumber, profile.phoneNumber);
    await SharedPrefsHelper.setString(email, profile.email);
    await SharedPrefsHelper.setString(city, profile.city);
    await SharedPrefsHelper.setString(district, profile.district);
    await SharedPrefsHelper.setString(country, profile.country);
    await SharedPrefsHelper.setString(status, profile.status);
  }

  static Future<PartnerProfileModel> load() async {
    return PartnerProfileModel(
      partnerCode: await SharedPrefsHelper.getString(partnerCode),
      companyName: await SharedPrefsHelper.getString(companyName),
      ownerName: await SharedPrefsHelper.getString(ownerName),
      crNumber: await SharedPrefsHelper.getString(crNumber),
      phoneNumber: await SharedPrefsHelper.getString(phoneNumber),
      email: await SharedPrefsHelper.getString(email),
      city: await SharedPrefsHelper.getString(city),
      district: await SharedPrefsHelper.getString(district),
      country: await SharedPrefsHelper.getString(country),
      status: await SharedPrefsHelper.getString(status),
    );
  }
}
