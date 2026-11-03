import 'package:dio/dio.dart';
import '../../services/api_service.dart';
import '../../services/endpoints.dart';

class AuthRepository {
  //otp up
  Future<Response?> postapipartnerlogin(requestBody) async {
    return await ApiService.post(
      EndPoints.apipostpartnerlogin,
      requestBody,
      requireAuthToken: false,
    );
  }

  Future<Response> postapipartnerregister(requestBody) async {
    return await ApiService.post(
      EndPoints.apipostpartnerregister,
      requestBody,
      requireAuthToken: false,
    );
  }

  Future<void> partnerLogout() async {
    await ApiService.post(
      EndPoints.apiPostLogout, // ex: partners/logout
      {},
      requireAuthToken: true,
    );
  }

  /// Permanently deletes the signed-in partner's account.
  ///
  /// The backend identifies the partner from the JWT and requires the
  /// confirmation word, so only that word is sent. Errors are rethrown so the
  /// screen can show the server message (e.g. HTTP 409 for active jobs).
  Future<dynamic> deletePartnerAccount({
    String confirmation = 'DELETE',
    String? reason,
  }) async {
    return await ApiService.delete(
      EndPoints.apiDeleteMyPartnerAccount,
      requireAuthToken: true,
      throwOnError: true,
      data: {
        'confirmation': confirmation,
        if (reason != null && reason.isNotEmpty) 'reason': reason,
      },
    );
  }

  Future<Response> getPartnerRegistrationStatus(String partnerId) async {
    return await ApiService.get(
      '${EndPoints.apiGetPartnerRegistrationStatus}/$partnerId',
      requireAuthToken: false,
    );
  }

  Future<Response> registerPartnerFcmToken(requestBody) async {
    return await ApiService.put(
      EndPoints.apiPutPartnerFcmToken,
      requestBody,
      requireAuthToken: true,
    );
  }

  Future<Response> savePendingPartnerFcmToken(
    String partnerId,
    String fcmToken,
  ) async {
    return await ApiService.put(
      '${EndPoints.apipostpartnerregister}/$partnerId/fcm-token',
      {"fcmToken": fcmToken},
      requireAuthToken: false,
    );
  }
}
