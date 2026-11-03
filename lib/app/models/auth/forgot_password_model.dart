// Models for the partner forgot-password flow:
//   1. POST partners/forgot-password/send-otp
//   2. POST partners/forgot-password/verify-otp
//   3. POST partners/forgot-password/reset-password

/// Partner returned by the forgot-password endpoints.
class ForgotPasswordPartnerModel {
  final String id;
  final String partnerCode;
  final String companyName;
  final String ownerName;
  final String username;
  final String phoneNumber;
  final String email;

  ForgotPasswordPartnerModel({
    required this.id,
    required this.partnerCode,
    required this.companyName,
    required this.ownerName,
    required this.username,
    required this.phoneNumber,
    required this.email,
  });

  factory ForgotPasswordPartnerModel.fromJson(Map<String, dynamic> json) {
    return ForgotPasswordPartnerModel(
      id: json['id']?.toString() ?? '',
      partnerCode: json['partner_code']?.toString() ?? '',
      companyName: json['company_name']?.toString() ?? '',
      ownerName: json['owner_name']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }
}

/// Response of `send-otp`.
class SendOtpModel {
  final bool success;
  final String message;
  final String mobile;
  final String mobileMasked;

  /// OTP length (6) – configured on the server (OTP_LENGTH).
  final int otpLength;

  /// OTP validity (PARTNER_OTP_TTL_MINUTES, default 300 seconds).
  final int expiresInSeconds;

  /// Cooldown before a new code can be requested
  /// (PARTNER_OTP_RESEND_COOLDOWN_SECONDS, default 60 seconds).
  final int resendAfterSeconds;

  final ForgotPasswordPartnerModel? partner;

  SendOtpModel({
    required this.success,
    required this.message,
    required this.mobile,
    required this.mobileMasked,
    required this.otpLength,
    required this.expiresInSeconds,
    required this.resendAfterSeconds,
    this.partner,
  });

  factory SendOtpModel.fromJson(Map<String, dynamic> json) {
    return SendOtpModel(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      mobile: json['mobile']?.toString() ?? '',
      mobileMasked: json['mobile_masked']?.toString() ?? '',
      otpLength: _asInt(json['otp_length'], fallback: 6),
      expiresInSeconds: _asInt(json['expires_in_seconds'], fallback: 300),
      resendAfterSeconds: _asInt(json['resend_after_seconds'], fallback: 60),
      partner: json['partner'] != null
          ? ForgotPasswordPartnerModel.fromJson(
              Map<String, dynamic>.from(json['partner']),
            )
          : null,
    );
  }
}

/// Response of `verify-otp`.
class VerifyOtpModel {
  final bool success;
  final bool verified;
  final String message;
  final String resetToken;

  /// Reset-token validity (PARTNER_RESET_TOKEN_TTL_MINUTES, default 900 s).
  final int tokenExpiresInSeconds;

  final String mobileMasked;
  final ForgotPasswordPartnerModel? partner;

  VerifyOtpModel({
    required this.success,
    required this.verified,
    required this.message,
    required this.resetToken,
    required this.tokenExpiresInSeconds,
    required this.mobileMasked,
    this.partner,
  });

  factory VerifyOtpModel.fromJson(Map<String, dynamic> json) {
    return VerifyOtpModel(
      success: json['success'] == true,
      verified: json['verified'] == true,
      message: json['message']?.toString() ?? '',
      resetToken: json['reset_token']?.toString() ?? '',
      tokenExpiresInSeconds: _asInt(
        json['token_expires_in_seconds'],
        fallback: 900,
      ),
      mobileMasked: json['mobile_masked']?.toString() ?? '',
      partner: json['partner'] != null
          ? ForgotPasswordPartnerModel.fromJson(
              Map<String, dynamic>.from(json['partner']),
            )
          : null,
    );
  }
}

/// Response of `reset-password`.
class ResetPasswordModel {
  final bool success;
  final String message;

  /// The username the partner signs in with – used to prefill the login form.
  final String loginIdentifier;
  final ForgotPasswordPartnerModel? partner;

  ResetPasswordModel({
    required this.success,
    required this.message,
    required this.loginIdentifier,
    this.partner,
  });

  factory ResetPasswordModel.fromJson(Map<String, dynamic> json) {
    return ResetPasswordModel(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      loginIdentifier: json['login_identifier']?.toString() ?? '',
      partner: json['partner'] != null
          ? ForgotPasswordPartnerModel.fromJson(
              Map<String, dynamic>.from(json['partner']),
            )
          : null,
    );
  }
}

int _asInt(dynamic value, {required int fallback}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}
