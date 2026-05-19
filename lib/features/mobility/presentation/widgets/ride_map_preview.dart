import 'package:flutter/material.dart';

import '../../domain/entities/geo_point.dart';
import '../../domain/entities/ride.dart';

class RideMapPreview extends StatelessWidget {
  const RideMapPreview({super.key, required this.ride});

  final Ride ride;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SizedBox(
        height: 360,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CustomPaint(
            painter: _RideMapPainter(
              ride: ride,
              colorScheme: Theme.of(context).colorScheme,
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Align(
                alignment: Alignment.topLeft,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE4EAF0)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      'Google Maps adapter slot',
                      style: Theme.of(context)
                          .textTheme
                          .labelLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RideMapPainter extends CustomPainter {
  const _RideMapPainter({required this.ride, required this.colorScheme});

  final Ride ride;
  final ColorScheme colorScheme;

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()..color = const Color(0xFFEAF1F7);
    canvas.drawRect(Offset.zero & size, background);

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.72)
      ..strokeWidth = 1;

    for (double x = 32; x < size.width; x += 54) {
      canvas.drawLine(Offset(x, 0), Offset(x - 80, size.height), gridPaint);
    }
    for (double y = 24; y < size.height; y += 52) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y + 42), gridPaint);
    }

    final pickup = _project(ride.pickup, size);
    final dropoff = _project(ride.dropoff, size);
    final driver = _project(ride.driver.position, size);
    final passenger = _project(ride.passenger.position, size);

    final routePaint = Paint()
      ..color = colorScheme.primary
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final route = Path()
      ..moveTo(pickup.dx, pickup.dy)
      ..quadraticBezierTo(
        size.width * 0.58,
        size.height * 0.42,
        dropoff.dx,
        dropoff.dy,
      );
    canvas.drawPath(route, routePaint);

    _drawPin(canvas, pickup, colorScheme.secondary, 'P');
    _drawPin(canvas, dropoff, colorScheme.tertiary, 'D');
    _drawPin(canvas, passenger.translate(-14, 18), const Color(0xFF6B7280), 'R');
    _drawDriver(canvas, driver);
  }

  @override
  bool shouldRepaint(covariant _RideMapPainter oldDelegate) {
    return oldDelegate.ride != ride;
  }

  Offset _project(GeoPoint point, Size size) {
    const minLat = -12.098;
    const maxLat = -12.028;
    const minLng = -77.064;
    const maxLng = -77.034;

    final x = ((point.longitude - minLng) / (maxLng - minLng)) * size.width;
    final y = (1 - ((point.latitude - minLat) / (maxLat - minLat))) *
        size.height;

    return Offset(
      x.clamp(42, size.width - 42).toDouble(),
      y.clamp(58, size.height - 42).toDouble(),
    );
  }

  void _drawPin(Canvas canvas, Offset offset, Color color, String label) {
    final paint = Paint()..color = color;
    canvas.drawCircle(offset, 15, paint);

    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      offset - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }

  void _drawDriver(Canvas canvas, Offset offset) {
    final shadowPaint = Paint()..color = Colors.black.withValues(alpha: 0.12);
    canvas.drawCircle(offset.translate(0, 4), 20, shadowPaint);

    final paint = Paint()..color = const Color(0xFF102A43);
    final taxiBody = RRect.fromRectAndRadius(
      Rect.fromCenter(center: offset, width: 42, height: 28),
      const Radius.circular(7),
    );
    canvas.drawRRect(taxiBody, paint);

    final windowPaint = Paint()..color = const Color(0xFFBDEBFF);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: offset.translate(0, -6), width: 24, height: 9),
        const Radius.circular(4),
      ),
      windowPaint,
    );
  }
}
