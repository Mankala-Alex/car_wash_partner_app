class EndPoints {
  //auth
  static const apipostpartnerlogin = 'partners/auth/login';
  static const apipostvalidatecoupon = 'coupons/partner/validate-coupon';
  static const apipostpartnerregister = 'partners/register';
  static const apigetcustomerdetails = 'coupons/partner-details';
  static const apipostredeemcoupon = 'coupons/partner/redeem-coupon';
  static const apigetPartnerServices = "/partners";
  static const apigetPartnerServiceHistory = "/partners";
  static const apiGetPartnerProfile = '/partners/me';
  // Admin-maintained catalog the partner picks its offerings from.
  static const apiGetServices = 'services';
  static const apiPostChangePassword = 'partners/change-password';

  //forgot password
  static const apiPostForgotPasswordSendOtp =
      'partners/forgot-password/send-otp';
  static const apiPostForgotPasswordResendOtp =
      'partners/forgot-password/resend-otp';
  static const apiPostForgotPasswordVerifyOtp =
      'partners/forgot-password/verify-otp';
  static const apiPostForgotPasswordResetPassword =
      'partners/forgot-password/reset-password';

  static const apiPostLogout = 'partners/logout';

  //technicians (partner adds his own technicians; the admin must approve them)
  static const apiGetMyTechnicians = 'partner/technicians';
  static const apiPostTechnician = 'partner/technicians';
  static const apiPutTechnician = 'partner/technicians';
  static const apiDeleteTechnician = 'partner/technicians';
  static const apiGetAssignableServiceAreas = 'partner/service-areas';

  //one technician's full details (profile + counters + the jobs he did)
  // -> partner/technicians/:id/summary
  // -> partner/technicians/:id/bookings?status=&page=&limit=
  // -> partner/technicians/:id/bookings/:bookingId
  static const apiGetTechnicianActivity = 'partner/technicians';

  //account deletion (App Store / Play Store requirement)
  static const apiDeleteMyPartnerAccount = 'partners/me';
  static const apiGetPartnerRegistrationStatus = 'partners/register/status';
  static const String apiPutPartnerFcmToken = '/partners/fcm-token';
}
