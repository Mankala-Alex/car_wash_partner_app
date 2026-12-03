import 'package:dio/dio.dart';
import '../../services/api_service.dart';
import '../../services/endpoints.dart';

class ProfileRepository {
  /// `GET /partners/me` — the authenticated partner's own profile.
  Future<Map<String, dynamic>?> getPartnerProfile() async {
    final dynamic response = await ApiService.get(
      EndPoints.apiGetPartnerProfile,
      requireAuthToken: true,
    );

    final data = response?.data;

    if (data is! Map) return null;

    // The endpoint exposes the profile under both `partner` and `data`.
    final partner = data['partner'] ?? data['data'];

    return partner is Map<String, dynamic> ? partner : null;
  }

  //otp up
  Future<Response> getPartnerServices(String partnerId) async {
    return await ApiService.get(
      "${EndPoints.apigetPartnerServices}/$partnerId/services",
      requireAuthToken: true,
    );
  }

  /// The admin-maintained service catalog ("Services & Pricing" in the portal).
  /// A partner may only offer a service from this list — no free typing.
  Future<Response> getCatalogServices() async {
    return await ApiService.get(
      EndPoints.apiGetServices,
      requireAuthToken: true,
    );
  }

  Future<Response> addPartnerService(
    String partnerId,
    Map<String, dynamic> body,
  ) async {
    return await ApiService.post(
      "${EndPoints.apigetPartnerServices}/$partnerId/services",
      body,
      requireAuthToken: true,
    );
  }

  Future<Response> editService(
    String partnerId,
    String serviceId,
    Map<String, dynamic> body,
  ) async {
    return await ApiService.put(
      "/partners/$partnerId/services/$serviceId",
      body,
      requireAuthToken: true,
    );
  }

  Future<Response> deleteService(String partnerId, String serviceId) async {
    return await ApiService.delete(
      "/partners/$partnerId/services/$serviceId",
      requireAuthToken: true,
    );
  }

  Future<Response> changePartnerPassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    return await ApiService.post(
      EndPoints.apiPostChangePassword,
      {
        "current_password": currentPassword,
        "new_password": newPassword,
        "confirm_password": confirmPassword,
      },
      requireAuthToken: true, // ✅ MUST BE TRUE
    );
  }
}
