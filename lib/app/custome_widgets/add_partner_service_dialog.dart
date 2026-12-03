import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:car_wash_partner/app/helpers/flutter_toast.dart';
import 'package:car_wash_partner/app/helpers/shared_preferences.dart';
import 'package:car_wash_partner/app/models/profile/catalog_service_model.dart';
import 'package:car_wash_partner/app/repositories/profile/profile_repostory.dart';
import 'package:car_wash_partner/app/theme/app_theme.dart';

/// AddPartnerServiceDialog
///
/// Lets the partner offer one of the services the ADMIN already created in the
/// web portal ("Services & Pricing"). Typing a name/description is gone: the
/// service is picked from a dropdown and only the price is editable.
///
/// When [allowedServiceIds] / [allowedServiceNames] are given (the coupon's
/// "Partner eligible services"), every other catalog service is shown disabled
/// and greyed out, because a coupon could never be redeemed on it.
class AddPartnerServiceDialog extends StatefulWidget {
  /// Services the partner already offers (hidden from the dropdown).
  final List<String> existingCatalogServiceIds;

  /// Coupon restriction: catalog ids the coupon can be used for (empty = any).
  final List<String> allowedServiceIds;

  /// Coupon restriction by name, for catalog rows the partner linked by name.
  final List<String> allowedServiceNames;

  const AddPartnerServiceDialog({
    super.key,
    this.existingCatalogServiceIds = const [],
    this.allowedServiceIds = const [],
    this.allowedServiceNames = const [],
  });

  @override
  State<AddPartnerServiceDialog> createState() =>
      _AddPartnerServiceDialogState();
}

class _AddPartnerServiceDialogState extends State<AddPartnerServiceDialog> {
  final ProfileRepository repository = ProfileRepository();
  final TextEditingController priceCtrl = TextEditingController();

  List<CatalogServiceModel> catalog = [];
  CatalogServiceModel? selected;
  String? partnerId;

  bool isLoading = true;
  bool isSaving = false;
  String? loadError;

  bool get hasCouponRestriction =>
      widget.allowedServiceIds.isNotEmpty ||
      widget.allowedServiceNames.isNotEmpty;

  bool get isArabic => Get.locale?.languageCode == 'ar';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    priceCtrl.dispose();
    super.dispose();
  }

  bool isAllowed(CatalogServiceModel service) {
    if (!hasCouponRestriction) return true;
    if (widget.allowedServiceIds.contains(service.id)) return true;
    final name = service.name.trim().toLowerCase();
    return widget.allowedServiceNames.any(
      (allowed) => allowed.trim().toLowerCase() == name,
    );
  }

  bool isAlreadyAdded(CatalogServiceModel service) {
    return widget.existingCatalogServiceIds.contains(service.id);
  }

  Future<void> _load() async {
    try {
      partnerId = await SharedPrefsHelper.getString("partnerId");

      final resp = await repository.getCatalogServices();
      final data = resp.data;
      final list = data is List
          ? data
          : (data is Map && data['data'] is List ? data['data'] as List : []);

      final services = list
          .whereType<Map>()
          .map(
            (item) =>
                CatalogServiceModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .where((service) => service.isActive)
          .toList();

      if (!mounted) return;
      setState(() {
        catalog = services;
        isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        loadError = "failed_to_load_services".tr;
      });
    }
  }

  void _select(CatalogServiceModel? service) {
    if (service == null) return;
    setState(() {
      selected = service;
      // Pre-fill with the catalog price; the partner may change it.
      priceCtrl.text = service.price.toStringAsFixed(2);
    });
  }

  Future<void> _submit() async {
    if (selected == null) {
      errorToast("please_select_a_service".tr);
      return;
    }

    final price = double.tryParse(priceCtrl.text.trim());
    if (price == null || price <= 0) {
      errorToast("price_must_be_positive".tr);
      return;
    }

    if ((partnerId ?? '').isEmpty) {
      errorToast("failed_to_add_service".tr);
      return;
    }

    setState(() => isSaving = true);
    try {
      await repository.addPartnerService(partnerId!, {
        "service_id": selected!.id,
        "price": price,
      });

      successToast("service_added_successfully".tr);
      Get.back(result: true);
    } catch (e) {
      // Show the backend's reason (already added, unknown service, ...).
      errorToast(_errorMessage(e));
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  String _errorMessage(dynamic error) {
    try {
      final data = error?.response?.data;
      if (data is Map && data['error'] != null) {
        return data['error'].toString();
      }
    } catch (_) {
      // fall through
    }
    return "failed_to_add_service".tr;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.bgLight,
      insetPadding: const EdgeInsets.all(20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(child: _body()),
      ),
    );
  }

  Widget _body() {
    if (isLoading) {
      return const SizedBox(
        height: 180,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (loadError != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loadError!,
            style: const TextStyle(color: Colors.red, fontSize: 15),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => Get.back(result: false),
              child: Text("cancel".tr),
            ),
          ),
        ],
      );
    }

    final usable =
        catalog.where((service) => !isAlreadyAdded(service)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "add_new_service".tr,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(
          "service_from_catalog_hint".tr,
          style: const TextStyle(fontSize: 13, color: Colors.black54),
        ),
        const SizedBox(height: 18),

        Text(
          "service_name".tr,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: selected?.id,
          isExpanded: true,
          hint: Text("select_service".tr),
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: usable.map((service) {
            final allowed = isAllowed(service);
            return DropdownMenuItem<String>(
              value: service.id,
              enabled: allowed,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      service.displayName(isArabic),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: allowed ? Colors.black87 : Colors.black38,
                      ),
                    ),
                  ),
                  if (!allowed)
                    Text(
                      "not_covered_by_coupon".tr,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black38,
                      ),
                    ),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value == null) return;
            CatalogServiceModel? service;
            for (final item in usable) {
              if (item.id == value) {
                service = item;
                break;
              }
            }
            if (service == null) return;
            if (!isAllowed(service)) {
              errorToast("coupon_service_not_eligible".tr);
              return;
            }
            _select(service);
          },
        ),
        if (usable.isEmpty) ...[
          const SizedBox(height: 8),
          Text(
            "all_services_already_added".tr,
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
        ],

        // Description comes from the admin catalog — read only.
        if (selected != null) ...[
          const SizedBox(height: 16),
          Text(
            "description".tr,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.black12),
            ),
            child: Text(
              selected!.displayDescription(isArabic).isEmpty
                  ? '—'
                  : selected!.displayDescription(isArabic),
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
          ),
        ],

        const SizedBox(height: 16),
        Text("price".tr, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: priceCtrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            hintText: "0.00",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 24),

        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: isSaving ? null : () => Get.back(result: false),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text("cancel".tr),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: isSaving ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondaryLight,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        "add_service".tr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
