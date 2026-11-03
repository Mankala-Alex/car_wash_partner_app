/// Partner profile as returned by `GET /api/partners/me`
/// (same object exposed under both `partner` and `data`).
class PartnerProfileModel {
  final String id;
  final String partnerCode;
  final String companyName;
  final String ownerName;
  final String crNumber;
  final String phoneNumber;
  final String email;
  final String username;
  final String streetName;
  final String district;
  final String city;
  final String country;
  final String zip;
  final String status;

  const PartnerProfileModel({
    this.id = "",
    this.partnerCode = "",
    this.companyName = "",
    this.ownerName = "",
    this.crNumber = "",
    this.phoneNumber = "",
    this.email = "",
    this.username = "",
    this.streetName = "",
    this.district = "",
    this.city = "",
    this.country = "",
    this.zip = "",
    this.status = "",
  });

  factory PartnerProfileModel.fromJson(Map<String, dynamic> json) {
    String read(List<String> keys) {
      for (final key in keys) {
        final value = json[key];
        if (value != null && value.toString().trim().isNotEmpty) {
          return value.toString().trim();
        }
      }
      return "";
    }

    return PartnerProfileModel(
      id: read(['id']),
      partnerCode: read(['partner_code']),
      companyName: read(['company_name', 'name']),
      ownerName: read(['owner_name']),
      crNumber: read(['cr_number']),
      phoneNumber: read(['phone_number', 'mobile']),
      email: read(['email', 'contact_email']),
      username: read(['username']),
      streetName: read(['street_name', 'street']),
      district: read(['district']),
      city: read(['city']),
      country: read(['country']),
      zip: read(['zip', 'zip_code', 'postal_code']),
      status: read(['status']),
    );
  }

  /// `APPROVED` -> `Approved`
  String get statusLabel {
    if (status.isEmpty) return "";

    final lower = status.toLowerCase().replaceAll('_', ' ');

    return lower
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  bool get isEmpty =>
      id.isEmpty &&
      partnerCode.isEmpty &&
      companyName.isEmpty &&
      ownerName.isEmpty;
}
