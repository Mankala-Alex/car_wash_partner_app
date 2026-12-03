import 'package:car_wash_partner/app/controllers/location/location_picker_controller.dart';
import 'package:car_wash_partner/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Full-screen Google Map used to add any location (not just the current one).
///
/// Returns a `MapLocation` through `Get.back(result: ...)`.
class LocationPickerView extends GetView<LocationPickerController> {
  const LocationPickerView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                // ---------------- MAP ----------------
                Positioned.fill(
                  child: GoogleMap(
                    initialCameraPosition: controller.initialCameraPosition,
                    onMapCreated: controller.onMapCreated,
                    onCameraMove: controller.onCameraMove,
                    onCameraIdle: controller.onCameraIdle,
                    onTap: controller.onMapTap,
                    mapType: MapType.normal,
                    myLocationButtonEnabled: false,
                    myLocationEnabled: false,
                    zoomControlsEnabled: false,
                    compassEnabled: false,
                    mapToolbarEnabled: false,
                  ),
                ),

                // ---------------- CENTRE PIN ----------------
                const IgnorePointer(child: Center(child: _CenterPin())),

                // ---------------- SEARCH ----------------
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _searchBar(context),
                        _searchResults(),
                      ],
                    ),
                  ),
                ),

                // ---------------- MY LOCATION ----------------
                Positioned(
                  right: 16,
                  bottom: 16,
                  child: FloatingActionButton.small(
                    heroTag: 'location_picker_my_location',
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.secondaryLight,
                    elevation: 3,
                    onPressed: controller.goToCurrentLocation,
                    child: Obx(
                      () => controller.isLocating.value
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ---------------- BOTTOM PANEL ----------------
          _bottomPanel(context),
        ],
      ),
    );
  }

  // =========================================================
  // SEARCH BAR
  // =========================================================

  Widget _searchBar(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          const Padding(
            padding: EdgeInsetsDirectional.only(start: 14),
            child: Icon(Icons.search, color: Colors.black45),
          ),
          Expanded(
            child: TextField(
              controller: controller.searchController,
              focusNode: controller.searchFocus,
              textInputAction: TextInputAction.search,
              onChanged: controller.onSearchChanged,
              onSubmitted: (_) => controller.submitSearch(),
              decoration: InputDecoration(
                hintText: 'search_location_hint'.tr,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                hintStyle: const TextStyle(fontSize: 15),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller.searchController,
            builder: (context, value, _) {
              if (value.text.isEmpty) {
                return Obx(
                  () => controller.isSearching.value
                      ? const Padding(
                          padding: EdgeInsetsDirectional.only(end: 14),
                          child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : const SizedBox(width: 8),
                );
              }

              return IconButton(
                icon: const Icon(Icons.close, size: 20),
                color: Colors.black45,
                onPressed: controller.clearSearch,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _searchResults() {
    return Obx(() {
      if (controller.searchResults.isEmpty) {
        return const SizedBox.shrink();
      }

      return Container(
        margin: const EdgeInsets.only(top: 10),
        constraints: const BoxConstraints(maxHeight: 280),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: ListView.separated(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            itemCount: controller.searchResults.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = controller.searchResults[index];

              return ListTile(
                leading: const Icon(
                  Icons.place_outlined,
                  color: AppColors.secondaryLight,
                ),
                title: Text(
                  item.mainText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: item.description == item.mainText
                    ? null
                    : Text(
                        item.description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                onTap: () => controller.selectSuggestion(item),
              );
            },
          ),
        ),
      );
    });
  }

  // =========================================================
  // BOTTOM PANEL
  // =========================================================

  Widget _bottomPanel(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.location_on,
                  color: AppColors.secondaryLight,
                ),
                const SizedBox(width: 8),
                Text(
                  'selected_location'.tr,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Obx(
                  () => controller.isResolvingAddress.value
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const SizedBox.shrink(),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: Get.back,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Obx(
              () => Text(
                controller.address.value.isEmpty
                    ? 'move_map_to_select'.tr
                    : controller.address.value,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.35,
                  color: Colors.black87,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Obx(
              () => Text(
                '${controller.center.value.latitude.toStringAsFixed(6)}, '
                '${controller.center.value.longitude.toStringAsFixed(6)}',
                style: const TextStyle(fontSize: 12, color: Colors.black45),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: controller.confirmSelection,
                icon: const Icon(Icons.check_circle_outline),
                label: Text(
                  'confirm_location'.tr,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.secondaryLight,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

/// The pin that marks the selected point (it always stays in the map centre).
class _CenterPin extends StatelessWidget {
  const _CenterPin();

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.location_on,
            size: 46,
            color: AppColors.secondaryLight,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          Container(
            width: 16,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(50),
            ),
          ),
        ],
      ),
    );
  }
}
