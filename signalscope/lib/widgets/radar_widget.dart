import 'dart:math';
import 'package:flutter/material.dart';
import '../models/scanned_device.dart';
import '../theme/app_theme.dart';

class RadarWidget extends StatefulWidget {
  final List<ScannedDevice> devices;
  const RadarWidget({super.key, required this.devices});

  @override
  State<RadarWidget> createState() => _RadarWidgetState();
}

class _RadarWidgetState extends State<RadarWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 3))
      ..repeat();
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.bg1,
        border: Border.all(color: AppTheme.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('LIVE RADAR',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500,
                  color: AppTheme.textSecondary, letterSpacing: 0.5)),
          const SizedBox(height: 16),
          Center(
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (_, __) => CustomPaint(
                size: const Size(180, 180),
                painter: _RadarPainter(
                  sweep: _ctrl.value * 2 * pi,
                  devices: widget.devices,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  final double sweep;
  final List<ScannedDevice> devices;

  _RadarPainter({required this.sweep, required this.devices});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2 - 2;

    // Grid rings
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (final ring in [0.33, 0.6, 1.0]) {
      canvas.drawCircle(Offset(cx, cy), r * ring, gridPaint);
    }

    // Cross lines
    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, cy), Offset(size.width, cy), linePaint);
    canvas.drawLine(Offset(cx, 0), Offset(cx, size.height), linePaint);

    // Sweep gradient
    final sweepPaint = Paint()
      ..shader = SweepGradient(
        startAngle: sweep - 0.8,
        endAngle: sweep,
        colors: [
          AppTheme.blue.withOpacity(0),
          AppTheme.blue.withOpacity(0.35),
        ],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));

    canvas.drawCircle(Offset(cx, cy), r, sweepPaint);

    // Sweep arm
    final armPaint = Paint()
      ..color = AppTheme.blue.withOpacity(0.8)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(cx, cy),
      Offset(cx + r * cos(sweep - pi / 2), cy + r * sin(sweep - pi / 2)),
      armPaint,
    );

    // Center dot
    canvas.drawCircle(
        Offset(cx, cy), 3, Paint()..color = AppTheme.blue);
    canvas.drawCircle(
        Offset(cx, cy), 6,
        Paint()
          ..color = AppTheme.blue.withOpacity(0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8);

    // Device blips - deterministic positions based on device id hash
    final rng = Random(42);
    for (int i = 0; i < min(devices.length, 8); i++) {
      final d = devices[i];
      final angle = rng.nextDouble() * 2 * pi;
      // Map RSSI (-30 strongest → -100 weakest) to radius
      final norm = (d.rssi.clamp(-100, -30) + 30).abs() / 70.0;
      final radius = 10 + norm * (r - 14);
      final bx = cx + radius * cos(angle);
      final by = cy + radius * sin(angle);

      Color blipColor;
      if (d.threatLevel == ThreatLevel.danger) {
        blipColor = AppTheme.red;
      } else if (d.type == DeviceType.wifi) {
        blipColor = AppTheme.blue;
      } else if (d.type == DeviceType.bluetooth) {
        blipColor = AppTheme.purple;
      } else {
        blipColor = AppTheme.amber;
      }

      // Glow ring for threats
      if (d.threatLevel == ThreatLevel.danger) {
        canvas.drawCircle(
            Offset(bx, by), 9,
            Paint()
              ..color = blipColor.withOpacity(0.25)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1);
      }

      canvas.drawCircle(
          Offset(bx, by), d.threatLevel == ThreatLevel.danger ? 4 : 3.5,
          Paint()..color = blipColor);
    }
  }

  @override
  bool shouldRepaint(_RadarPainter old) =>
      old.sweep != sweep || old.devices != devices;
}
