import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Pill showing the state of ONE job of a technician.
///
/// Two different things are possible:
///   * the technician DECLINED the job (`rejected: true`) -> red "Rejected"
///   * the job itself: COMPLETED / IN_PROGRESS / PENDING / CANCELLED ...
class TechnicianJobStatusChip extends StatelessWidget {
  const TechnicianJobStatusChip({
    super.key,
    required this.status,
    this.rejected = false,
    this.compact = false,
  });

  /// Normalised upper-case booking status.
  final String status;

  /// true when the technician rejected this job.
  final bool rejected;

  /// Smaller paddings for the list rows.
  final bool compact;

  String get _normalized => status.trim().toUpperCase();

  String get _label {
    if (rejected) return "job_status_rejected".tr;

    switch (_normalized) {
      case "COMPLETED":
        return "job_status_completed".tr;
      case "ASSIGNED":
      case "ARRIVED":
      case "IN_PROGRESS":
        return "job_status_in_progress".tr;
      case "PENDING":
        return "job_status_pending".tr;
      case "CANCELLED":
        return "job_status_cancelled".tr;
      case "REJECTED":
        return "job_status_rejected".tr;
      default:
        return _normalized.isEmpty ? "-" : _normalized;
    }
  }

  ({Color background, Color text, Color dot}) get _colors {
    if (rejected || _normalized == "REJECTED") {
      return (
        background: const Color(0xFFFEE2E2),
        text: const Color(0xFFB91C1C),
        dot: const Color(0xFFDC2626),
      );
    }

    switch (_normalized) {
      case "COMPLETED":
        return (
          background: const Color(0xFFD1FAE5),
          text: const Color(0xFF047857),
          dot: const Color(0xFF10B981),
        );
      case "ASSIGNED":
      case "ARRIVED":
      case "IN_PROGRESS":
        return (
          background: const Color(0xFFFFF3CD),
          text: const Color(0xFFB45309),
          dot: const Color(0xFFF59E0B),
        );
      case "PENDING":
        return (
          background: const Color(0xFFEAF4FF),
          text: const Color(0xFF0C8CE9),
          dot: const Color(0xFF0C8CE9),
        );
      case "CANCELLED":
        return (
          background: const Color(0xFFF3F4F6),
          text: const Color(0xFF6B7280),
          dot: const Color(0xFF9CA3AF),
        );
      default:
        return (
          background: const Color(0xFFF3F4F6),
          text: const Color(0xFF6B7280),
          dot: const Color(0xFF9CA3AF),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = _colors;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: colors.dot,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            _label,
            style: TextStyle(
              fontSize: compact ? 10 : 11,
              fontWeight: FontWeight.w700,
              color: colors.text,
            ),
          ),
        ],
      ),
    );
  }
}
