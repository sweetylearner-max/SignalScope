import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/scanned_device.dart';
import '../theme/app_theme.dart';

// ── Stat card ──────────────────────────────────────────────
class StatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  const StatCard({super.key, required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: AppTheme.bg1,
        border: Border.all(color: AppTheme.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: GoogleFonts.jetBrainsMono(
                  fontSize: 28, fontWeight: FontWeight.w300, color: color, height: 1)),
          const SizedBox(height: 6),
          Text(label,
              style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}

// ── Alert banner ───────────────────────────────────────────
class ThreatAlert extends StatefulWidget {
  final ScannedDevice device;
  const ThreatAlert({super.key, required this.device});

  @override
  State<ThreatAlert> createState() => _ThreatAlertState();
}

class _ThreatAlertState extends State<ThreatAlert>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat(reverse: true);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Container(
        margin: const EdgeInsets.fromLTRB(20, 14, 20, 0),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.redDim,
          border: Border.all(color: AppTheme.red.withOpacity(0.2 + _ctrl.value * 0.15)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Container(
              width: 6, height: 6,
              decoration: BoxDecoration(
                color: AppTheme.red,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: AppTheme.red.withOpacity(0.6), blurRadius: 8)],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Suspicious device detected',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500,
                          color: Color(0xFFFCA5A5))),
                  const SizedBox(height: 2),
                  Text('${widget.device.name} · ${widget.device.rssi} dBm · ${widget.device.distanceLabel}',
                      style: GoogleFonts.jetBrainsMono(fontSize: 10, color: AppTheme.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Signal bars ────────────────────────────────────────────
class SignalBars extends StatelessWidget {
  final int bars; // 1–5
  final Color color;
  const SignalBars({super.key, required this.bars, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(5, (i) {
        final h = 3.0 + i * 2.8;
        final on = i < bars;
        return Container(
          width: 3,
          height: h,
          margin: const EdgeInsets.only(left: 2),
          decoration: BoxDecoration(
            color: on ? color : AppTheme.bg3,
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }
}

// ── Device row ─────────────────────────────────────────────
class DeviceRow extends StatelessWidget {
  final ScannedDevice device;
  final VoidCallback? onTap;

  const DeviceRow({super.key, required this.device, this.onTap});

  Color get _typeColor {
    if (device.threatLevel == ThreatLevel.danger) return AppTheme.red;
    switch (device.type) {
      case DeviceType.wifi: return AppTheme.blue;
      case DeviceType.bluetooth: return AppTheme.purple;
      case DeviceType.ble: return AppTheme.amber;
      case DeviceType.unknown: return AppTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDanger = device.threatLevel == ThreatLevel.danger;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDanger ? AppTheme.redDim : AppTheme.bg1,
          border: Border.all(
              color: isDanger ? AppTheme.red.withOpacity(0.2) : AppTheme.border),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              width: 34, height: 34,
              decoration: BoxDecoration(
                color: isDanger
                    ? AppTheme.red.withOpacity(0.12)
                    : AppTheme.bg3,
                border: Border.all(
                    color: isDanger
                        ? AppTheme.red.withOpacity(0.2)
                        : AppTheme.border),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(child: Text(device.icon, style: const TextStyle(fontSize: 15))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(device.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isDanger ? const Color(0xFFFCA5A5) : AppTheme.textPrimary)),
                  const SizedBox(height: 2),
                  Text('${device.typeLabel} · ${device.details ?? ''}',
                      style: GoogleFonts.jetBrainsMono(
                          fontSize: 10, color: AppTheme.textSecondary)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (isDanger)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.red.withOpacity(0.15),
                      border: Border.all(color: AppTheme.red.withOpacity(0.25)),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text('THREAT',
                        style: GoogleFonts.jetBrainsMono(
                            fontSize: 9, color: const Color(0xFFF87171))),
                  )
                else
                  SignalBars(bars: device.signalBars, color: _typeColor),
                const SizedBox(height: 5),
                Text(device.distanceLabel,
                    style: GoogleFonts.jetBrainsMono(
                        fontSize: 10, color: AppTheme.textDim)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Section label ──────────────────────────────────────────
class SectionLabel extends StatelessWidget {
  final String title;
  final String? count;
  const SectionLabel({super.key, required this.title, this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title.toUpperCase(),
              style: const TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w500,
                  color: AppTheme.textSecondary, letterSpacing: 0.5)),
          if (count != null)
            Text(count!,
                style: GoogleFonts.jetBrainsMono(
                    fontSize: 10, color: AppTheme.textDim)),
        ],
      ),
    );
  }
}
