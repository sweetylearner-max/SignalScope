import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/scanned_device.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class DeviceDetailScreen extends StatelessWidget {
  final ScannedDevice device;
  const DeviceDetailScreen({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    final isDanger = device.threatLevel == ThreatLevel.danger;
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(
                        color: AppTheme.bg1,
                        border: Border.all(color: AppTheme.border2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Center(
                          child: Text('←', style: TextStyle(fontSize: 16,
                              color: AppTheme.textPrimary))),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text('Device Details',
                      style: const TextStyle(fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary)),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // Hero card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isDanger ? AppTheme.redDim : AppTheme.bg1,
                      border: Border.all(
                          color: isDanger
                              ? AppTheme.red.withOpacity(0.2)
                              : AppTheme.border),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 48, height: 48,
                          decoration: BoxDecoration(
                            color: isDanger
                                ? AppTheme.red.withOpacity(0.15)
                                : AppTheme.bg2,
                            border: Border.all(
                                color: isDanger
                                    ? AppTheme.red.withOpacity(0.25)
                                    : AppTheme.border2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(child: Text(device.icon,
                              style: const TextStyle(fontSize: 22))),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(device.name,
                                  style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: isDanger
                                          ? const Color(0xFFFCA5A5)
                                          : AppTheme.textPrimary)),
                              const SizedBox(height: 4),
                              Text(device.typeLabel,
                                  style: GoogleFonts.jetBrainsMono(
                                      fontSize: 11,
                                      color: AppTheme.textSecondary)),
                            ],
                          ),
                        ),
                        if (isDanger)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.red.withOpacity(0.15),
                              border: Border.all(
                                  color: AppTheme.red.withOpacity(0.3)),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text('THREAT',
                                style: GoogleFonts.jetBrainsMono(
                                    fontSize: 10,
                                    color: const Color(0xFFF87171))),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Signal card
                  _infoCard('Signal', [
                    _infoRow('RSSI', '${device.rssi} dBm'),
                    _infoRow('Signal strength',
                        '${device.signalBars}/5 bars'),
                    _infoRow('Est. distance', device.distanceLabel),
                  ]),

                  const SizedBox(height: 10),

                  // Identity card
                  _infoCard('Identity', [
                    _infoRow('MAC address',
                        device.macAddress ?? 'Unknown'),
                    _infoRow('Device type', device.typeLabel),
                    if (device.details != null)
                      _infoRow('Details', device.details!),
                  ]),

                  const SizedBox(height: 10),

                  // Time card
                  _infoCard('Timeline', [
                    _infoRow('First seen',
                        _formatTime(device.firstSeen)),
                    _infoRow('Last seen',
                        _formatTime(device.lastSeen)),
                  ]),

                  const SizedBox(height: 10),

                  // Threat assessment
                  _infoCard('Threat assessment', [
                    _infoRow('Level', _threatLabel(device.threatLevel)),
                    _infoRow('Reason', _threatReason(device)),
                  ], borderColor: isDanger
                      ? AppTheme.red.withOpacity(0.2)
                      : null),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard(String title, List<Widget> rows,
      {Color? borderColor}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bg1,
        border: Border.all(color: borderColor ?? AppTheme.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(),
              style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textSecondary,
                  letterSpacing: 0.8)),
          const SizedBox(height: 12),
          ...rows,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label,
                style: const TextStyle(
                    fontSize: 12, color: AppTheme.textSecondary)),
          ),
          Expanded(
            child: Text(value,
                style: GoogleFonts.jetBrainsMono(
                    fontSize: 11, color: AppTheme.textPrimary)),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    final s = t.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  String _threatLabel(ThreatLevel l) {
    switch (l) {
      case ThreatLevel.safe: return 'Safe';
      case ThreatLevel.suspicious: return 'Suspicious';
      case ThreatLevel.danger: return 'Threat';
    }
  }

  String _threatReason(ScannedDevice d) {
    if (d.threatLevel == ThreatLevel.danger) {
      return 'Unresolvable MAC, no service UUIDs, hidden identity';
    }
    if (d.threatLevel == ThreatLevel.suspicious) {
      if (d.type == DeviceType.wifi) return 'Open network or hidden SSID';
      return 'Non-connectable BLE with no services';
    }
    return 'No anomalies detected';
  }
}
