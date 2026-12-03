/// models/technician/technician_model.dart
///
/// A technician (employee) that belongs to the logged-in partner.
///
/// Technicians added from this app are created as PENDING and cannot log in to
/// the technician app until the admin approves them from the admin portal.
library;

import 'technician_activity_model.dart';

class TechnicianModel {
  final String id;
  final String empCode;
  final String firstName;
  final String lastName;
  final String designation;
  final String contactNumber;

  /// Login name the technician types in the technician app ("Employee ID").
  final String? userId;
  final String? city;
  final String? address;

  /// PENDING | APPROVED | REJECTED
  final String approvalStatus;

  /// Filled by the admin when the technician is rejected.
  final String? rejectionReason;

  final List<String> areaNames;

  /// What he is doing right now (FREE / ACCEPTED / AT_CUSTOMER / ON_JOB).
  /// Only present on the list/summary endpoints, null otherwise.
  final TechnicianCurrentStatus? currentStatus;

  const TechnicianModel({
    required this.id,
    required this.empCode,
    required this.firstName,
    required this.lastName,
    required this.designation,
    required this.contactNumber,
    required this.approvalStatus,
    this.userId,
    this.city,
    this.address,
    this.rejectionReason,
    this.areaNames = const [],
    this.currentStatus,
  });

  String get fullName => "$firstName $lastName".trim();

  bool get isPending => approvalStatus == "PENDING";
  bool get isApproved => approvalStatus == "APPROVED";
  bool get isRejected => approvalStatus == "REJECTED";

  factory TechnicianModel.fromJson(Map<String, dynamic> json) {
    final zones = (json['service_zones'] as List?) ?? const [];
    final areas = (json['service_areas'] as List?) ?? const [];

    final names = <String>[
      ...zones.map((z) => (z is Map ? (z['name'] ?? '') : '').toString()),
      ...areas.map(
        (a) =>
            (a is Map ? (a['area_name'] ?? a['pincode'] ?? '') : '').toString(),
      ),
    ].where((name) => name.trim().isNotEmpty).toList();

    return TechnicianModel(
      id: (json['id'] ?? '').toString(),
      empCode: (json['emp_code'] ?? '').toString(),
      firstName: (json['first_name'] ?? '').toString(),
      lastName: (json['last_name'] ?? '').toString(),
      designation: (json['designation'] ?? '').toString(),
      contactNumber: (json['contact_number'] ?? '').toString(),
      userId: json['user_id']?.toString(),
      city: json['city']?.toString(),
      address: json['address']?.toString(),
      approvalStatus: (json['approval_status'] ?? 'APPROVED')
          .toString()
          .toUpperCase(),
      rejectionReason: json['rejection_reason']?.toString(),
      currentStatus: json['current_status'] is Map
          ? TechnicianCurrentStatus.fromJson(
              Map<String, dynamic>.from(json['current_status'] as Map),
            )
          : null,
      areaNames: names,
    );
  }
}

/// One entry of the "service areas" multi-select: a map zone or a pincode area.
class AssignableArea {
  final String id;
  final String name;
  final String? nameAr;
  final String? city;

  /// true = map zone (`service_zones`), false = legacy pincode area.
  final bool isZone;

  const AssignableArea({
    required this.id,
    required this.name,
    required this.isZone,
    this.nameAr,
    this.city,
  });

  /// Arabic label when available (the admin can leave it empty).
  String label(bool isArabic) {
    if (isArabic && (nameAr ?? '').trim().isNotEmpty) return nameAr!;
    return name;
  }

  factory AssignableArea.fromZoneJson(Map<String, dynamic> json) =>
      AssignableArea(
        id: (json['id'] ?? '').toString(),
        name: (json['name'] ?? '').toString(),
        nameAr: json['name_ar']?.toString(),
        city: json['city']?.toString(),
        isZone: true,
      );

  factory AssignableArea.fromAreaJson(Map<String, dynamic> json) =>
      AssignableArea(
        id: (json['id'] ?? '').toString(),
        name: (json['area_name'] ?? json['pincode'] ?? '').toString(),
        city: json['city']?.toString(),
        isZone: false,
      );
}
