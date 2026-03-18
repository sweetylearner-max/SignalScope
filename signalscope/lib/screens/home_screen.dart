import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/scanner_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/radar_widget.dart';
import '../widgets/heatmap_widget.dart';
import 'device_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  final _tabs = ['Radar', 'WiFi', 'Bluetooth', 'Heatmap'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ScannerService>().startScan();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            _buildSummary(),
            _buildAlert(),
            _buildTabs(),
            Expanded(child: _buildContent()),
            _buildFAB(),
          ],
        ),
      ),
    );
  }

  // ── Top bar ──────────────────────────────────────────────
  Widget _buildTopBar() {
    return Consumer<ScannerService>(
      builder: (_, svc, __) => Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppTheme.border))),
        child: Row(
          children: [
            RichText(
              text: TextSpan(
                style: GoogleFonts.jetBrainsMono(
                    fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textPrimary),
                children: const [
                  TextSpan(text: 'signal'),
                  TextSpan(text: '/', style: TextStyle(color: AppTheme.textDim)),
                  TextSpan(text: 'scope'),
                ],
              ),
            ),
            const Spacer(),
            if (svc.isScanning) _liveChip(),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () => _showSettings(context),
              child: Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: AppTheme.bg1,
                  border: Border.all(color: AppTheme.border2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(child: Text('⚙', style: TextStyle(fontSize: 14))),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _liveChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.greenDim,
        border: Border.all(color: AppTheme.green.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _PulseDot(color: AppTheme.green),
          const SizedBox(width: 5),
          Text('Live', style: GoogleFonts.jetBrainsMono(
              fontSize: 10, color: AppTheme.green, letterSpacing: 0.5)),
        ],
      ),
    );
  }

  // ── Summary ──────────────────────────────────────────────
  Widget _buildSummary() {
    return Consumer<ScannerService>(
      builder: (_, svc, __) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: Row(
          children: [
            Expanded(child: StatCard(
                value: '${svc.wifiCount}', label: 'WiFi', color: AppTheme.blue)),
            const SizedBox(width: 8),
            Expanded(child: StatCard(
                value: '${svc.btCount}', label: 'Bluetooth', color: AppTheme.purple)),
            const SizedBox(width: 8),
            Expanded(child: StatCard(
                value: '${svc.threatCount}', label: 'Threats', color: AppTheme.red)),
          ],
        ),
      ),
    );
  }

  // ── Alert ────────────────────────────────────────────────
  Widget _buildAlert() {
    return Consumer<ScannerService>(
      builder: (_, svc, __) {
        if (svc.threats.isEmpty) return const SizedBox.shrink();
        return ThreatAlert(device: svc.threats.first);
      },
    );
  }

  // ── Tabs ─────────────────────────────────────────────────
  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Row(
        children: List.generate(_tabs.length, (i) => Padding(
          padding: const EdgeInsets.only(right: 4),
          child: GestureDetector(
            onTap: () => setState(() => _tab = i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: _tab == i ? AppTheme.bg2 : Colors.transparent,
                border: _tab == i
                    ? Border.all(color: AppTheme.border2)
                    : null,
                borderRadius: BorderRadius.circular(7),
              ),
              child: Text(_tabs[i],
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: _tab == i ? AppTheme.textPrimary : AppTheme.textSecondary,
                      letterSpacing: 0.1)),
            ),
          ),
        )),
      ),
    );
  }

  // ── Content ──────────────────────────────────────────────
  Widget _buildContent() {
    return Consumer<ScannerService>(
      builder: (_, svc, __) {
        switch (_tab) {
          case 0: return _radarTab(svc);
          case 1: return _listTab(svc.wifiDevices, 'WiFi networks');
          case 2: return _listTab(svc.bluetoothDevices, 'Bluetooth & BLE');
          case 3: return _heatmapTab(svc);
          default: return const SizedBox();
        }
      },
    );
  }

  Widget _radarTab(ScannerService svc) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        RadarWidget(devices: svc.devices),
        const SizedBox(height: 12),
        SectionLabel(
            title: 'Detected devices',
            count: '${svc.devices.length} found'),
        ...svc.devices.take(6).map((d) => DeviceRow(
          device: d,
          onTap: () => _openDetail(d),
        )),
        if (svc.devices.length > 6)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Center(
              child: Text('+${svc.devices.length - 6} more',
                  style: GoogleFonts.jetBrainsMono(
                      fontSize: 10, color: AppTheme.textDim)),
            ),
          ),
      ],
    );
  }

  Widget _listTab(List devices, String title) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionLabel(title: title, count: '${devices.length} found'),
        if (devices.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Text('No devices found',
                  style: TextStyle(color: AppTheme.textDim, fontSize: 13)),
            ),
          ),
        ...devices.map((d) => DeviceRow(device: d, onTap: () => _openDetail(d))),
      ],
    );
  }

  Widget _heatmapTab(ScannerService svc) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [HeatmapWidget(devices: svc.devices)],
    );
  }

  // ── FAB ──────────────────────────────────────────────────
  Widget _buildFAB() {
    return Consumer<ScannerService>(
      builder: (_, svc, __) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: svc.isScanning ? null : () => svc.startScan(),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    color: AppTheme.textPrimary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (svc.isScanning) ...[
                        SizedBox(
                          width: 10, height: 10,
                          child: CircularProgressIndicator(
                              strokeWidth: 1.5,
                              color: AppTheme.bg),
                        ),
                        const SizedBox(width: 7),
                        Text('Scanning...',
                            style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.bg)),
                      ] else ...[
                        Text('Start Scan',
                            style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.bg)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: svc.isScanning ? () => svc.stopScan() : () => svc.clearDevices(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                decoration: BoxDecoration(
                  color: AppTheme.bg1,
                  border: Border.all(color: AppTheme.border2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  svc.isScanning ? 'Stop' : 'Clear',
                  style: GoogleFonts.jetBrainsMono(
                      fontSize: 12, color: AppTheme.textSecondary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDetail(device) {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => DeviceDetailScreen(device: device)));
  }

  void _showSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.bg1,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Settings', style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary)),
            const SizedBox(height: 20),
            _settingRow('Scan interval', '5 seconds'),
            _settingRow('BLE scan', 'Enabled'),
            _settingRow('WiFi scan', 'Enabled'),
            _settingRow('Threat alerts', 'On'),
          ],
        ),
      ),
    );
  }

  Widget _settingRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(
              fontSize: 13, color: AppTheme.textPrimary)),
          Text(value, style: GoogleFonts.jetBrainsMono(
              fontSize: 11, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}

// Pulse dot widget
class _PulseDot extends StatefulWidget {
  final Color color;
  const _PulseDot({required this.color});

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat(reverse: true);
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => Container(
        width: 5, height: 5,
        decoration: BoxDecoration(
          color: widget.color.withOpacity(0.4 + _ctrl.value * 0.6),
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(
              color: widget.color.withOpacity(_ctrl.value * 0.6),
              blurRadius: 6)],
        ),
      ),
    );
  }
}
