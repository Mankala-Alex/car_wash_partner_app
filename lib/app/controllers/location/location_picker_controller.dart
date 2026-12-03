import 'dart:async';

import 'package:car_wash_partner/app/config/maps_config.dart';
import 'package:car_wash_partner/app/helpers/flutter_toast.dart';
import 'package:car_wash_partner/app/models/location/map_location.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// One entry of the search dropdown.
class PlaceSuggestion {
  const PlaceSuggestion({
    required this.placeId,
    required this.description,
    required this.mainText,
  });

  final String placeId;
  final String description;
  final String mainText;
}

/// Controller for the full-screen "add location" map picker.
///
/// The user can either move the map / tap on it, search for an address, or jump
/// to the device's current position. [confirmSelection] pops the screen and
/// returns a [MapLocation].
class LocationPickerController extends GetxController {
  /// Riyadh — used when the caller did not provide a starting point.
  static const LatLng _fallbackCenter = LatLng(24.7136, 46.6753);

  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocus = FocusNode();

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 12),
    ),
  );
  final geo.Geocoding _geocoding = geo.Geocoding();

  /// Point under the centre pin — the value that gets returned.
  final Rx<LatLng> center = _fallbackCenter.obs;

  final RxString address = ''.obs;
  final RxBool isResolvingAddress = false.obs;
  final RxBool isSearching = false.obs;
  final RxBool isLocating = false.obs;
  final RxList<PlaceSuggestion> searchResults = <PlaceSuggestion>[].obs;

  LatLng _startCenter = _fallbackCenter;
  Timer? _searchDebounce;
  String? _lastResolvedKey;

  /// Set by [onMapCreated] once the platform view is ready.
  GoogleMapController? _mapController;

  CameraPosition get initialCameraPosition =>
      CameraPosition(target: _startCenter, zoom: 16);

  @override
  void onInit() {
    super.onInit();

    final args = Get.arguments;
    if (args is Map) {
      final lat = _asDouble(args['latitude']);
      final lng = _asDouble(args['longitude']);
      if (lat != null && lng != null && (lat != 0 || lng != 0)) {
        _startCenter = LatLng(lat, lng);
      }
    }

    center.value = _startCenter;
    _resolveAddress(_startCenter);
  }

  // =========================================================
  // MAP CALLBACKS
  // =========================================================

  void onMapCreated(GoogleMapController controller) {
    _mapController = controller;
  }

  void onCameraMove(CameraPosition position) {
    center.value = position.target;
  }

  void onCameraIdle() {
    _resolveAddress(center.value);
  }

  void onMapTap(LatLng point) {
    searchResults.clear();
    searchFocus.unfocus();
    center.value = point;
    _mapController?.animateCamera(CameraUpdate.newLatLng(point));
  }

  // =========================================================
  // SEARCH
  // =========================================================

  void onSearchChanged(String value) {
    _searchDebounce?.cancel();
    final query = value.trim();

    if (query.length < 3) {
      searchResults.clear();
      return;
    }

    _searchDebounce = Timer(
      const Duration(milliseconds: 450),
      () => _searchPlaces(query),
    );
  }

  void clearSearch() {
    _searchDebounce?.cancel();
    searchController.clear();
    searchResults.clear();
  }

  /// Called when the keyboard search action is pressed (or when the user taps
  /// the search icon): jumps straight to the typed address when there is no
  /// suggestion to pick from.
  Future<void> submitSearch() async {
    final query = searchController.text.trim();
    if (query.isEmpty) return;

    _searchDebounce?.cancel();
    if (searchResults.isNotEmpty) return;

    searchFocus.unfocus();
    isSearching.value = true;
    try {
      final locations = await _geocoding.locationFromAddress(query);
      if (locations.isEmpty) {
        errorToast('no_search_results'.tr);
        return;
      }
      await _moveTo(
        LatLng(locations.first.latitude, locations.first.longitude),
      );
    } catch (_) {
      errorToast('no_search_results'.tr);
    } finally {
      isSearching.value = false;
    }
  }

  Future<void> _searchPlaces(String query) async {
    isSearching.value = true;
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'https://maps.googleapis.com/maps/api/place/autocomplete/json',
        queryParameters: {
          'input': query,
          'key': MapsConfig.apiKey,
          'language': Get.locale?.languageCode ?? 'en',
          'components': 'country:sa',
        },
      );

      final predictions =
          (response.data?['predictions'] as List<dynamic>?) ?? const [];

      searchResults.assignAll(
        predictions.map((raw) {
          final map = Map<String, dynamic>.from(raw as Map);
          final formatting = (map['structured_formatting'] as Map?) ??
              const <String, dynamic>{};
          final description = (map['description'] ?? '').toString();
          return PlaceSuggestion(
            placeId: (map['place_id'] ?? '').toString(),
            description: description,
            mainText: (formatting['main_text'] ?? description).toString(),
          );
        }).where((s) => s.placeId.isNotEmpty),
      );
    } catch (_) {
      // Places autocomplete is not available for this key (or offline).
      // [submitSearch] falls back to the native geocoder.
      searchResults.clear();
    } finally {
      isSearching.value = false;
    }
  }

  Future<void> selectSuggestion(PlaceSuggestion suggestion) async {
    searchResults.clear();
    searchFocus.unfocus();
    searchController.text = suggestion.description;
    FocusManager.instance.primaryFocus?.unfocus();

    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'https://maps.googleapis.com/maps/api/place/details/json',
        queryParameters: {
          'place_id': suggestion.placeId,
          'key': MapsConfig.apiKey,
          'fields': 'geometry',
        },
      );

      final result = response.data?['result'] as Map?;
      final geometry = result?['geometry'] as Map?;
      final location = geometry?['location'] as Map?;
      final lat = _asDouble(location?['lat']);
      final lng = _asDouble(location?['lng']);

      if (lat == null || lng == null) {
        await _geocodeText(suggestion.description);
        return;
      }

      await _moveTo(LatLng(lat, lng));
      address.value = suggestion.description;
    } catch (_) {
      await _geocodeText(suggestion.description);
    }
  }

  Future<void> _geocodeText(String text) async {
    try {
      final locations = await _geocoding.locationFromAddress(text);
      if (locations.isEmpty) return;
      await _moveTo(
        LatLng(locations.first.latitude, locations.first.longitude),
      );
    } catch (_) {
      // Nothing else we can do — the user can still move the map manually.
    }
  }

  // =========================================================
  // CURRENT LOCATION
  // =========================================================

  Future<void> goToCurrentLocation() async {
    if (isLocating.value) return;
    isLocating.value = true;

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        errorToast('location_service_disabled'.tr);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        errorToast('location_permission_denied'.tr);
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      await _moveTo(LatLng(position.latitude, position.longitude));
    } catch (_) {
      errorToast('unable_to_get_location'.tr);
    } finally {
      isLocating.value = false;
    }
  }

  // =========================================================
  // CONFIRM
  // =========================================================

  Future<void> confirmSelection() async {
    final point = center.value;

    var result = MapLocation(
      latitude: point.latitude,
      longitude: point.longitude,
      address: address.value,
    );

    // Enrich with the address parts so the registration form can be prefilled.
    try {
      final placemarks = await _geocoding.placemarkFromCoordinates(
        point.latitude,
        point.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        result = MapLocation(
          latitude: point.latitude,
          longitude: point.longitude,
          address: result.hasAddress
              ? result.address
              : _formatPlacemark(place, point),
          street:
              _firstNonEmpty([place.thoroughfare, place.street, place.name]),
          district: _firstNonEmpty(
            [place.subLocality, place.subAdministrativeArea],
          ),
          city: _firstNonEmpty(
            [
              place.locality,
              place.subAdministrativeArea,
              place.administrativeArea
            ],
          ),
          country: _firstNonEmpty([place.country]),
          zip: _firstNonEmpty([place.postalCode]),
        );
      }
    } catch (_) {
      // Keep whatever we already have (coordinates only).
    }

    Get.back(result: result);
  }

  // =========================================================
  // HELPERS
  // =========================================================

  Future<void> _moveTo(LatLng point) async {
    _lastResolvedKey = null;
    center.value = point;
    await _mapController?.animateCamera(CameraUpdate.newLatLng(point));
    await _resolveAddress(point);
  }

  Future<void> _resolveAddress(LatLng point) async {
    final key =
        '${point.latitude.toStringAsFixed(5)},${point.longitude.toStringAsFixed(5)}';
    if (key == _lastResolvedKey) return;
    _lastResolvedKey = key;

    isResolvingAddress.value = true;
    try {
      final placemarks = await _geocoding.placemarkFromCoordinates(
        point.latitude,
        point.longitude,
      );
      address.value = placemarks.isEmpty
          ? _coordinatesText(point)
          : _formatPlacemark(placemarks.first, point);
    } catch (_) {
      // No geocoder available — show the raw coordinates instead.
      address.value = _coordinatesText(point);
    } finally {
      isResolvingAddress.value = false;
    }
  }

  String _formatPlacemark(geo.Placemark place, LatLng point) {
    final parts = _firstNonEmptyList([
      place.name,
      place.thoroughfare,
      place.subLocality,
      place.locality,
      place.administrativeArea,
      place.country,
    ]);

    if (parts.isEmpty) return _coordinatesText(point);
    return parts.join(', ');
  }

  String _coordinatesText(LatLng point) =>
      '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';

  List<String> _firstNonEmptyList(List<String?> values) {
    final seen = <String>[];
    for (final value in values) {
      final text = (value ?? '').trim();
      if (text.isEmpty) continue;
      if (seen.any((e) => e.toLowerCase() == text.toLowerCase())) continue;
      seen.add(text);
    }
    return seen;
  }

  String _firstNonEmpty(List<String?> values) {
    final list = _firstNonEmptyList(values);
    return list.isEmpty ? '' : list.first;
  }

  double? _asDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    searchController.dispose();
    searchFocus.dispose();
    super.onClose();
  }
}
