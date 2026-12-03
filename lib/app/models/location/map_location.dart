/// A location picked on the map (or searched for) by the user.
class MapLocation {
  const MapLocation({
    required this.latitude,
    required this.longitude,
    this.address = '',
    this.street = '',
    this.district = '',
    this.city = '',
    this.country = '',
    this.zip = '',
  });

  final double latitude;
  final double longitude;

  /// Human readable address of the picked point (best effort).
  final String address;

  final String street;
  final String district;
  final String city;
  final String country;
  final String zip;

  bool get hasAddress => address.trim().isNotEmpty;

  @override
  String toString() =>
      'MapLocation($latitude, $longitude${hasAddress ? ', $address' : ''})';
}
