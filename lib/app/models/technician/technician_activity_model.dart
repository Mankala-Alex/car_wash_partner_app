/// models/technician/technician_activity_model.dart
///
/// Everything the partner can see about ONE technician's work:
///
///   GET /api/partner/technicians/:id/summary   -> [TechnicianStats]
///   GET /api/partner/technicians/:id/bookings  -> [TechnicianJobModel] list
///   GET .../bookings/:bookingId                -> [TechnicianJobDetailModel]
///
/// A technician has TWO kinds of activity, and both are counted:
///   ACCEPTED -> jobs that were assigned to him (completed / in progress / ...)
///   REJECTED -> jobs he declined from the technician app
class TechnicianStats {
  /// Accepted + rejected jobs.
  final int total;

  /// Jobs that were assigned to this technician.
  final int accepted;
  final int completed;
  final int inProgress;
  final int pending;
  final int cancelled;

  /// Jobs he declined.
  final int rejected;

  /// Money of the completed jobs (SAR).
  final double completedAmount;

  /// accepted / total in percent (0-100).
  final int acceptanceRate;

  final int reviewsCount;
  final double? averageRating;

  const TechnicianStats({
    required this.total,
    required this.accepted,
    required this.completed,
    required this.inProgress,
    required this.pending,
    required this.cancelled,
    required this.rejected,
    required this.completedAmount,
    required this.acceptanceRate,
    required this.reviewsCount,
    this.averageRating,
  });

  factory TechnicianStats.fromJson(Map<String, dynamic> json) {
    return TechnicianStats(
      total: _asInt(json['total']),
      accepted: _asInt(json['accepted']),
      completed: _asInt(json['completed']),
      inProgress: _asInt(json['in_progress']),
      pending: _asInt(json['pending']),
      cancelled: _asInt(json['cancelled']),
      rejected: _asInt(json['rejected']),
      completedAmount: _asDouble(json['completed_amount']),
      acceptanceRate: _asInt(json['acceptance_rate']),
      reviewsCount: _asInt(json['reviews_count']),
      averageRating: json['average_rating'] == null
          ? null
          : _asDouble(json['average_rating']),
    );
  }

  /// Empty state used before the first load.
  static const empty = TechnicianStats(
    total: 0,
    accepted: 0,
    completed: 0,
    inProgress: 0,
    pending: 0,
    cancelled: 0,
    rejected: 0,
    completedAmount: 0,
    acceptanceRate: 0,
    reviewsCount: 0,
  );
}

/// One row of the technician's job list.
class TechnicianJobModel {
  final String id;
  final String bookingCode;

  /// COMPLETED | ASSIGNED | ARRIVED | IN_PROGRESS | PENDING | CANCELLED | REJECTED
  final String status;

  /// ACCEPTED | REJECTED — did the technician take this job?
  final String workerAction;

  final String? customerName;
  final String? customerPhone;
  final String? serviceName;
  final String? serviceNameAr;
  final String? vehicle;
  final String? address;
  final String? zoneName;
  final String? areaName;
  final String? scheduledAt;

  /// "27/10/2026, 11:00 AM" (Saudi time, formatted by the backend).
  final String? scheduledAt12h;

  /// "11:00 AM"
  final String? scheduledTime12h;

  final double amount;
  final String? paymentStatus;
  final String? paymentMethod;
  final String? rejectionReason;

  const TechnicianJobModel({
    required this.id,
    required this.bookingCode,
    required this.status,
    required this.workerAction,
    required this.amount,
    this.customerName,
    this.customerPhone,
    this.serviceName,
    this.serviceNameAr,
    this.vehicle,
    this.address,
    this.zoneName,
    this.areaName,
    this.scheduledAt,
    this.scheduledAt12h,
    this.scheduledTime12h,
    this.paymentStatus,
    this.paymentMethod,
    this.rejectionReason,
  });

  bool get isRejectedByTechnician => workerAction.toUpperCase() == 'REJECTED';
  bool get isCompleted => status.toUpperCase() == 'COMPLETED';
  bool get isCancelled => status.toUpperCase() == 'CANCELLED';
  bool get isInProgress => const [
    'ASSIGNED',
    'ARRIVED',
    'IN_PROGRESS',
  ].contains(status.toUpperCase());

  /// Service name in the current language (falls back to English).
  String serviceLabel(bool isArabic) {
    if (isArabic && (serviceNameAr ?? '').trim().isNotEmpty) {
      return serviceNameAr!;
    }
    return serviceName ?? '';
  }

  factory TechnicianJobModel.fromJson(Map<String, dynamic> json) {
    return TechnicianJobModel(
      id: (json['id'] ?? '').toString(),
      bookingCode: (json['booking_code'] ?? json['id'] ?? '').toString(),
      status: (json['status'] ?? '').toString().toUpperCase(),
      workerAction: (json['worker_action'] ?? 'ACCEPTED')
          .toString()
          .toUpperCase(),
      customerName: _asString(json['customer_name']),
      customerPhone: _asString(json['customer_phone']),
      serviceName: _asString(json['service_name']),
      serviceNameAr: _asString(json['service_name_ar']),
      vehicle: _asString(json['vehicle']),
      address: _asString(json['address']),
      zoneName: _asString(json['zone_name']),
      areaName: _asString(json['area_name']),
      scheduledAt: _asString(json['scheduled_at']),
      scheduledAt12h: _asString(json['scheduled_at_12h']),
      scheduledTime12h: _asString(json['scheduled_time_12h']),
      amount: _asDouble(json['amount']),
      paymentStatus: _asString(json['payment_status']),
      paymentMethod: _asString(json['payment_method']),
      rejectionReason: _asString(json['rejection_reason']),
    );
  }
}

/// One image / video of the job (BEFORE or AFTER the wash).
class TechnicianMediaModel {
  final String url;

  /// BEFORE | AFTER (empty when the partner app did not record a type).
  final String type;

  const TechnicianMediaModel({required this.url, required this.type});

  factory TechnicianMediaModel.fromJson(Map<String, dynamic> json) =>
      TechnicianMediaModel(
        url: (json['url'] ?? '').toString(),
        type: (json['type'] ?? '').toString().toUpperCase(),
      );

  bool get isBefore => type == 'BEFORE';
  bool get isAfter => type == 'AFTER';
}

/// Customer rating left after the job.
class TechnicianReviewModel {
  final int rating;
  final String? comment;

  const TechnicianReviewModel({required this.rating, this.comment});

  factory TechnicianReviewModel.fromJson(Map<String, dynamic> json) =>
      TechnicianReviewModel(
        rating: _asInt(json['rating']),
        comment: _asString(json['comment']),
      );
}

/// The complete detail of one job (`.../bookings/:bookingId`).
class TechnicianJobDetailModel {
  final TechnicianJobModel job;

  final String? customerName;
  final String? customerPhone;
  final String? customerEmail;
  final int? customerTotalVisits;

  final String? addressLine;
  final String? addressLabel;
  final String? houseNumber;
  final String? landmark;
  final String? pincode;
  final String? zoneName;
  final String? areaName;
  final double? latitude;
  final double? longitude;
  final String? slotDate;
  final String? slotTime;
  final String? serviceDescription;
  final String? serviceDescriptionAr;

  final double amount;
  final double? originalAmount;
  final double? discountAmount;
  final String? couponCode;
  final String? paymentStatus;
  final String? paymentMethod;
  final String? refundStatus;
  final double? refundAmount;

  final String? cancellationStatus;
  final String? cancellationReason;
  final String? cancellationNotes;

  final TechnicianReviewModel? review;
  final List<TechnicianMediaModel> images;
  final List<TechnicianMediaModel> videos;

  const TechnicianJobDetailModel({
    required this.job,
    required this.amount,
    required this.images,
    required this.videos,
    this.customerName,
    this.customerPhone,
    this.customerEmail,
    this.customerTotalVisits,
    this.addressLine,
    this.addressLabel,
    this.houseNumber,
    this.landmark,
    this.pincode,
    this.zoneName,
    this.areaName,
    this.latitude,
    this.longitude,
    this.slotDate,
    this.slotTime,
    this.serviceDescription,
    this.serviceDescriptionAr,
    this.originalAmount,
    this.discountAmount,
    this.couponCode,
    this.paymentStatus,
    this.paymentMethod,
    this.refundStatus,
    this.refundAmount,
    this.cancellationStatus,
    this.cancellationReason,
    this.cancellationNotes,
    this.review,
  });

  List<TechnicianMediaModel> get beforeImages =>
      images.where((image) => image.isBefore).toList();

  List<TechnicianMediaModel> get afterImages =>
      images.where((image) => image.isAfter).toList();

  String serviceLabel(bool isArabic) {
    if (isArabic && (job.serviceNameAr ?? '').trim().isNotEmpty) {
      return job.serviceNameAr!;
    }
    return job.serviceName ?? '';
  }

  factory TechnicianJobDetailModel.fromJson(Map<String, dynamic> json) {
    final jobJson = json['job'] is Map
        ? Map<String, dynamic>.from(json['job'] as Map)
        : <String, dynamic>{};
    final customer = json['customer'] is Map
        ? Map<String, dynamic>.from(json['customer'] as Map)
        : <String, dynamic>{};
    final address = json['address'] is Map
        ? Map<String, dynamic>.from(json['address'] as Map)
        : <String, dynamic>{};
    final money = json['money'] is Map
        ? Map<String, dynamic>.from(json['money'] as Map)
        : <String, dynamic>{};
    final cancellation = json['cancellation'] is Map
        ? Map<String, dynamic>.from(json['cancellation'] as Map)
        : <String, dynamic>{};
    final review = json['review'] is Map
        ? Map<String, dynamic>.from(json['review'] as Map)
        : null;

    return TechnicianJobDetailModel(
      job: TechnicianJobModel.fromJson(jobJson),
      customerName:
          _asString(customer['name']) ?? _asString(jobJson['customer_name']),
      customerPhone:
          _asString(customer['phone']) ?? _asString(jobJson['customer_phone']),
      customerEmail: _asString(customer['email']),
      customerTotalVisits: customer['total_visits'] == null
          ? null
          : _asInt(customer['total_visits']),
      addressLine: _asString(address['line']),
      addressLabel: _asString(address['label']),
      houseNumber: _asString(address['house_number']),
      landmark: _asString(address['landmark']),
      pincode: _asString(address['pincode']),
      zoneName: _asString(address['zone_name']),
      areaName: _asString(address['area_name']),
      latitude: address['latitude'] == null
          ? null
          : _asDouble(address['latitude']),
      longitude: address['longitude'] == null
          ? null
          : _asDouble(address['longitude']),
      slotDate: _asString(jobJson['slot_date']),
      slotTime: _asString(jobJson['slot_time']),
      serviceDescription: _asString(jobJson['service_description_en']),
      serviceDescriptionAr: _asString(jobJson['service_description_ar']),
      amount: _asDouble(money['amount'] ?? jobJson['amount']),
      originalAmount: money['original_amount'] == null
          ? null
          : _asDouble(money['original_amount']),
      discountAmount: money['discount_amount'] == null
          ? null
          : _asDouble(money['discount_amount']),
      couponCode: _asString(money['coupon_code']),
      paymentStatus: _asString(money['payment_status']),
      paymentMethod: _asString(money['payment_method']),
      refundStatus: _asString(money['refund_status']),
      refundAmount: money['refund_amount'] == null
          ? null
          : _asDouble(money['refund_amount']),
      cancellationStatus: _asString(cancellation['status']),
      cancellationReason:
          _asString(cancellation['reason_label']) ??
          _asString(cancellation['reason_code']),
      cancellationNotes: _asString(cancellation['notes']),
      review: review == null ? null : TechnicianReviewModel.fromJson(review),
      images: ((json['images'] as List?) ?? const [])
          .whereType<Map>()
          .map(
            (item) =>
                TechnicianMediaModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .where((media) => media.url.isNotEmpty)
          .toList(),
      videos: ((json['videos'] as List?) ?? const [])
          .whereType<Map>()
          .map(
            (item) =>
                TechnicianMediaModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .where((media) => media.url.isNotEmpty)
          .toList(),
    );
  }
}

// ---------------------------------------------------------------------------
// Live availability — "is he free right now?"
// ---------------------------------------------------------------------------

/// One job the technician is currently holding (assigned / arrived / washing).
class TechnicianActiveJob {
  final String id;
  final String bookingCode;

  /// ASSIGNED | ARRIVED | IN_PROGRESS
  final String status;
  final String? customerName;
  final String? customerPhone;
  final String? serviceName;
  final String? serviceNameAr;
  final String? vehicle;
  final String? address;

  /// "21/01/2026, 7:30 PM"
  final String? scheduledAt12h;

  const TechnicianActiveJob({
    required this.id,
    required this.bookingCode,
    required this.status,
    this.customerName,
    this.customerPhone,
    this.serviceName,
    this.serviceNameAr,
    this.vehicle,
    this.address,
    this.scheduledAt12h,
  });

  String serviceLabel(bool isArabic) {
    if (isArabic && (serviceNameAr ?? '').trim().isNotEmpty) {
      return serviceNameAr!;
    }
    return serviceName ?? '';
  }

  factory TechnicianActiveJob.fromJson(Map<String, dynamic> json) {
    return TechnicianActiveJob(
      id: (json['id'] ?? '').toString(),
      bookingCode: (json['booking_code'] ?? json['id'] ?? '').toString(),
      status: (json['status'] ?? '').toString().toUpperCase(),
      customerName: _asString(json['customer_name']),
      customerPhone: _asString(json['customer_phone']),
      serviceName: _asString(json['service_name']),
      serviceNameAr: _asString(json['service_name_ar']),
      vehicle: _asString(json['vehicle']),
      address: _asString(json['address']),
      scheduledAt12h: _asString(json['scheduled_at_12h']),
    );
  }
}

/// What the technician is doing RIGHT NOW.
class TechnicianCurrentStatus {
  /// No active booking — he can take a new job.
  static const String free = 'FREE';

  /// A job is assigned to him (on the way / accepted).
  static const String accepted = 'ACCEPTED';

  /// He arrived at the customer, the wash has not started.
  static const String atCustomer = 'AT_CUSTOMER';

  /// The wash is in progress.
  static const String onJob = 'ON_JOB';

  final String code;
  final bool isAvailable;
  final int activeCount;
  final List<TechnicianActiveJob> activeJobs;

  const TechnicianCurrentStatus({
    required this.code,
    required this.isAvailable,
    required this.activeCount,
    this.activeJobs = const [],
  });

  /// Fallback used before the first load / when the API did not send it.
  static const TechnicianCurrentStatus unknown = TechnicianCurrentStatus(
    code: free,
    isAvailable: true,
    activeCount: 0,
  );

  TechnicianActiveJob? get currentJob =>
      activeJobs.isEmpty ? null : activeJobs.first;

  bool get isFree => code == free;
  bool get isOnJob => code == onJob;

  factory TechnicianCurrentStatus.fromJson(Map<String, dynamic> json) {
    final jobs = ((json['active_jobs'] as List?) ?? const [])
        .whereType<Map>()
        .map(
          (item) =>
              TechnicianActiveJob.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();

    final currentJob = json['current_job'] is Map
        ? TechnicianActiveJob.fromJson(
            Map<String, dynamic>.from(json['current_job'] as Map),
          )
        : null;

    final list = jobs.isEmpty && currentJob != null ? [currentJob] : jobs;
    final code = (json['code'] ?? free).toString().toUpperCase();

    return TechnicianCurrentStatus(
      code: code,
      isAvailable: json['is_available'] == true || code == free,
      activeCount: jobCount(json['active_count']) ?? list.length,
      activeJobs: list,
    );
  }
}

// ---------------------------------------------------------------------------
// Parsing helpers — the API mixes numbers, numeric strings and nulls.
// ---------------------------------------------------------------------------

int? jobCount(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}

int _asInt(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString()) ?? 0;
}

double _asDouble(dynamic value) {
  if (value == null) return 0;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString()) ?? 0;
}

String? _asString(dynamic value) {
  final text = value?.toString().trim();
  if (text == null || text.isEmpty || text == 'null') return null;
  return text;
}
