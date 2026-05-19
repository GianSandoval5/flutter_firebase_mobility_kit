import 'geo_point.dart';

class TrackedActor {
  const TrackedActor({
    required this.id,
    required this.name,
    required this.position,
    required this.headingDegrees,
    required this.speedKmh,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final GeoPoint position;
  final double headingDegrees;
  final double speedKmh;
  final DateTime updatedAt;

  TrackedActor copyWith({
    GeoPoint? position,
    double? headingDegrees,
    double? speedKmh,
    DateTime? updatedAt,
  }) {
    return TrackedActor(
      id: id,
      name: name,
      position: position ?? this.position,
      headingDegrees: headingDegrees ?? this.headingDegrees,
      speedKmh: speedKmh ?? this.speedKmh,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
