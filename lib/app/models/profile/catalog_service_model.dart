/// CatalogServiceModel
///
/// One row of the admin-maintained catalog (`GET /api/services`,
/// "Services & Pricing" in the web portal). Partners can no longer type a
/// service by hand: they pick one of these and only set their price.
class CatalogServiceModel {
  final String id;
  final String name;
  final String? nameAr;
  final String? description;
  final String? descriptionAr;
  final double price;
  final bool isActive;

  CatalogServiceModel({
    required this.id,
    required this.name,
    this.nameAr,
    this.description,
    this.descriptionAr,
    required this.price,
    required this.isActive,
  });

  /// Name in the app language (falls back to the English name).
  String displayName(bool isArabic) {
    final arabic = (nameAr ?? '').trim();
    if (isArabic && arabic.isNotEmpty) return arabic;
    return name;
  }

  /// Description in the app language (falls back to the English one).
  String displayDescription(bool isArabic) {
    final arabic = (descriptionAr ?? '').trim();
    if (isArabic && arabic.isNotEmpty) return arabic;
    return (description ?? '').trim();
  }

  factory CatalogServiceModel.fromJson(Map<String, dynamic> json) {
    final english = (json['name_en'] ?? json['name'] ?? '').toString();
    return CatalogServiceModel(
      id: json['id'].toString(),
      name: english,
      nameAr: json['name_ar']?.toString(),
      description: (json['description_en'] ?? json['description'])?.toString(),
      descriptionAr: json['description_ar']?.toString(),
      price: double.tryParse((json['price'] ?? 0).toString()) ?? 0,
      isActive: json['isActive'] != false && json['is_active'] != false,
    );
  }
}
