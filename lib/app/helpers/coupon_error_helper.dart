import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:get/get.dart';

/// Translates a coupon API failure into a localized, user facing message.
///
/// The backend answers validation / redemption failures with HTTP 400 / 409 and
/// a body such as:
///   { "success": false, "error": "Coupon has already been used",
///     "reason": "ALREADY_USED" }
///
/// Dio throws on those status codes, so the `reason` has to be read from the
/// error response. Without this every failure collapses into a generic
/// "Validation failed" toast.
String couponErrorMessage(
  Object error, {
  String fallbackKey = "validation_failed",
}) {
  final fallback = fallbackKey.tr;

  if (error is! DioException) return fallback;

  final data = error.response?.data;

  Map? payload;
  if (data is Map) {
    payload = data;
  } else if (data is String && data.trim().isNotEmpty) {
    try {
      final decoded = jsonDecode(data);
      if (decoded is Map) payload = decoded;
    } catch (_) {
      // Not JSON — ignore, the fallback message will be used.
    }
  }

  final reason = payload?['reason']?.toString();
  final serverError = payload?['error']?.toString();

  switch (reason) {
    case 'ALREADY_USED':
    case 'REDEMPTION_CONFLICT':
      return "coupon_already_used".tr;
    case 'EXPIRED':
      return "coupon_expired".tr;
    case 'NOT_ACTIVE':
      return "coupon_not_active".tr;
    case 'NOT_FOUND':
      return "invalid_coupon".tr;
    case 'SERVICE_NOT_ELIGIBLE':
      return "coupon_service_not_eligible".tr;
    case 'PARTNER_SERVICE_UNAVAILABLE':
      return "partner_service_not_available".tr;
    case 'BOOKING_NOT_COMPLETED':
      return "booking_not_completed".tr;
    case 'MISSING_PARAMS':
      return "please_enter_a_valid_code".tr;
  }

  // No response at all means a network / timeout problem, not a coupon problem.
  if (error.response == null) return fallback;

  return (serverError != null && serverError.isNotEmpty)
      ? serverError
      : fallback;
}
