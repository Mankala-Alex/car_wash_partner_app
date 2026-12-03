import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:car_wash_partner/app/helpers/flutter_toast.dart';
import 'package:car_wash_partner/app/theme/app_theme.dart';

/// Phone helpers shared by the technician screens.
///
/// The old code called `launchUrl(tel:)` and ignored the result, so on any
/// device without a dialler (iOS simulator, tablet) tapping the phone icon did
/// absolutely nothing. These helpers always react: they open the dialler when
/// possible and otherwise copy the number and tell the user.

/// `0501234567` / `966501234567` / `+966 50 123 4567` -> `+966501234567`.
String normalizePhoneNumber(String raw) {
  var value = raw.toString().trim();
  if (value.isEmpty) return '';

  value = value.replaceAll(RegExp(r'[^0-9+]'), '');
  if (value.isEmpty) return '';

  if (value.startsWith('+')) return value;
  if (value.startsWith('00')) return '+${value.substring(2)}';
  if (value.startsWith('966')) return '+$value';
  // Local Saudi mobile: 05XXXXXXXX (10 digits) -> +9665XXXXXXXX
  if (value.startsWith('0') && value.length >= 9) {
    return '+966${value.substring(1)}';
  }
  if (value.length == 9) return '+966$value';

  return value;
}

/// Opens the dialler. Returns false when this device cannot place calls.
Future<bool> dialNumber(String phone) async {
  final number = normalizePhoneNumber(phone);
  if (number.isEmpty) return false;

  final uri = Uri(scheme: 'tel', path: number);
  try {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return true;
  } catch (_) {
    // Fall through to the next attempt.
  }
  try {
    return await launchUrl(uri, mode: LaunchMode.platformDefault);
  } catch (_) {
    return false;
  }
}

/// Opens the WhatsApp chat with this number (or the WhatsApp site).
Future<bool> messageOnWhatsApp(String phone) async {
  final digits = normalizePhoneNumber(phone).replaceAll('+', '');
  if (digits.isEmpty) return false;

  final appUri = Uri.parse('whatsapp://send?phone=$digits');
  final webUri = Uri.parse('https://wa.me/$digits');

  try {
    if (await launchUrl(appUri, mode: LaunchMode.externalApplication)) {
      return true;
    }
  } catch (_) {
    // WhatsApp is not installed — use the web link below.
  }
  try {
    return await launchUrl(webUri, mode: LaunchMode.externalApplication);
  } catch (_) {
    return false;
  }
}

/// Copies the number so the partner can still use it (call sheet fallback).
Future<void> copyPhoneNumber(String phone) async {
  final number = normalizePhoneNumber(phone);
  await Clipboard.setData(ClipboardData(text: number.isEmpty ? phone : number));
  successToast("number_copied".tr);
}

/// Bottom sheet with Call / Copy number.
///
/// Used from every phone icon in the technician screens: the partner always
/// sees a response, even when the device has no dialler.
Future<void> showContactActions({required String phone, String? name}) async {
  if (phone.trim().isEmpty) return;

  final number = normalizePhoneNumber(phone);

  await Get.bottomSheet<void>(
    Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          if ((name ?? '').trim().isNotEmpty)
            Text(
              name!.trim(),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          const SizedBox(height: 4),
          Text(
            number.isEmpty ? phone : number,
            style: const TextStyle(
              fontSize: 15,
              letterSpacing: 0.5,
              color: AppColors.textLightGrayLight,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: _sheetAction(
              icon: Icons.call,
              label: "call".tr,
              onTap: () async {
                Get.back();
                final started = await dialNumber(phone);
                if (!started) {
                  await copyPhoneNumber(phone);
                  errorToast("dialer_not_available".tr);
                }
              },
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              onPressed: () => copyPhoneNumber(phone),
              icon: const Icon(Icons.copy_all_outlined, size: 18),
              label: Text("copy_number".tr),
            ),
          ),
        ],
      ),
    ),
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
  );
}

Widget _sheetAction({
  required IconData icon,
  required String label,
  required VoidCallback onTap,
}) {
  return SizedBox(
    height: 46,
    child: ElevatedButton.icon(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.secondaryLight,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      icon: Icon(icon, size: 18),
      label: Text(label),
    ),
  );
}
