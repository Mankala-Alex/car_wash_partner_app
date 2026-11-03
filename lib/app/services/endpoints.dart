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

  //account deletion (App Store / Play Store requirement)
  static const apiDeleteMyPartnerAccount = 'partners/me';
  static const apiGetPartnerRegistrationStatus = 'partners/register/status';
  static const String apiPutPartnerFcmToken = '/partners/fcm-token';
}
