class GeoPoint {
  const GeoPoint({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  GeoPoint lerpTo(GeoPoint target, double progress) {
    return GeoPoint(
      latitude: latitude + ((target.latitude - latitude) * progress),
      longitude: longitude + ((target.longitude - longitude) * progress),
    );
  }
}
