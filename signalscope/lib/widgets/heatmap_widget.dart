import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/scanned_device.dart';
import '../theme/app_theme.dart';

class HeatmapWidget extends StatelessWidget {
  final List<ScannedDevice> devices;
  const HeatmapWidget({super.key, required this.devices});

  // Build a 7×14 intensity grid based on device positions/RSSI
  List<double> _buildGrid() {
    final grid = List<double>.filled(98, 0.0);
    final rng = Random(99);
    for (final d in devices) {
      final norm = (d.rssi.clamp(-100, -30) + 100) / 70.0;
      final cx = rng.nextInt(12) + 1;
      final cy = rng.nextInt(5) + 1;
      for (int r = 0; r < 98; r++) {
        final row = r ~/ 14;
        final col = r % 14;
        final dist = sqrt(pow(col - cx, 2) + pow(row - cy, 2));
        grid[r] = min(1.0, grid[r] + norm * max(0, 1 - dist / 4.0));
      }
    }
    return grid;
  }

  @override
  Widget build(BuildContext context) {
    final grid = _buildGrid();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bg1,
        border: Border.all(color: AppTheme.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('SIGNAL HEATMAP',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500,
                      color: AppTheme.textSecondary, letterSpacing: 0.5)),
              Row(
                children: [
                  Text('Weak', style: GoogleFonts.jetBrainsMono(
                      fontSize: 9, color: AppTheme.textDim)),
                  const SizedBox(width: 6),
                  Container(
                    width: 40, height: 3,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      gradient: const LinearGradient(
                          colors: [AppTheme.bg3, AppTheme.blue]),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text('Strong', style: GoogleFonts.jetBrainsMono(
                      fontSize: 9, color: AppTheme.textDim)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 14,
              crossAxisSpacing: 3,
              mainAxisSpacing: 3,
              childAspectRatio: 1,
            ),
            itemCount: 98,
            itemBuilder: (_, i) {
              final v = grid[i];
              Color color;
              if (v < 0.05) {
                color = Colors.white.withOpacity(0.02);
              } else {
                color = AppTheme.blue.withOpacity(0.06 + v * 0.7);
              }
              return Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: v > 0.7
                      ? [BoxShadow(
                          color: AppTheme.blue.withOpacity(v * 0.4),
                          blurRadius: 4)]
                      : null,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
