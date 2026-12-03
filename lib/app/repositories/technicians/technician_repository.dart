import 'package:dio/dio.dart';
import '../../services/api_service.dart';
import '../../services/endpoints.dart';

/// The partner's own technicians (`/api/partner/technicians`).
///
/// The partner id is taken from the JWT on the server, so no id is sent here.
class TechnicianRepository {
  /// GET /api/partner/technicians
  Future<Response> getTechnicians() async {
    return await ApiService.get(
          EndPoints.apiGetMyTechnicians,
          requireAuthToken: true,
        )
        as Response;
  }

  /// POST /api/partner/technicians — the technician is created as PENDING.
  Future<Response> createTechnician(Map<String, dynamic> body) async {
    return await ApiService.post(
          EndPoints.apiPostTechnician,
          body,
          requireAuthToken: true,
        )
        as Response;
  }

  /// PUT /api/partner/technicians/:id
  Future<Response> updateTechnician(
    String technicianId,
    Map<String, dynamic> body,
  ) async {
    return await ApiService.put(
          "${EndPoints.apiPutTechnician}/$technicianId",
          body,
          requireAuthToken: true,
        )
        as Response;
  }

  /// DELETE /api/partner/technicians/:id
  Future<void> deleteTechnician(String technicianId) async {
    await ApiService.delete(
      "${EndPoints.apiDeleteTechnician}/$technicianId",
      requireAuthToken: true,
      throwOnError: true,
    );
  }

  /// GET /api/partner/service-areas — zones + pincode areas the admin manages.
  Future<Response> getServiceAreas() async {
    return await ApiService.get(
          EndPoints.apiGetAssignableServiceAreas,
          requireAuthToken: true,
        )
        as Response;
  }

  /// GET /api/partner/technicians/:id/summary
  ///
  /// Profile (approval state, areas, contact) + job counters:
  /// total / accepted / completed / in progress / cancelled / rejected + rating.
  Future<Response> getTechnicianSummary(String technicianId) async {
    return await ApiService.get(
          "${EndPoints.apiGetTechnicianActivity}/$technicianId/summary",
          requireAuthToken: true,
        )
        as Response;
  }

  /// GET /api/partner/technicians/:id/bookings?status=&page=&limit=
  ///
  /// [status] is one of: all | accepted | completed | in_progress | pending |
  /// cancelled | rejected (the backend falls back to `all`).
  Future<Response> getTechnicianJobs(
    String technicianId, {
    String status = 'all',
    int page = 1,
    int limit = 20,
  }) async {
    return await ApiService.get(
          "${EndPoints.apiGetTechnicianActivity}/$technicianId/bookings",
          queryParameters: {'status': status, 'page': page, 'limit': limit},
          requireAuthToken: true,
        )
        as Response;
  }

  /// GET /api/partner/technicians/:id/bookings/:bookingId
  ///
  /// Everything about ONE job: customer, address, money, media and review.
  Future<Response> getTechnicianJobDetail(
    String technicianId,
    String bookingId,
  ) async {
    return await ApiService.get(
          "${EndPoints.apiGetTechnicianActivity}/$technicianId/bookings/$bookingId",
          requireAuthToken: true,
        )
        as Response;
  }
}
