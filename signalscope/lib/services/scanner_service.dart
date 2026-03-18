import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wifi_scan/wifi_scan.dart';
import '../models/scanned_device.dart';

class ScannerService extends ChangeNotifier {
  final Map<String, ScannedDevice> _devices = {};
  bool _isScanning = false;
  String _statusMessage = 'Ready to scan';
  Timer? _wifiTimer;
  StreamSubscription? _bleSubscription;

  List<ScannedDevice> get devices => _devices.values.toList()
    ..sort((a, b) => b.rssi.compareTo(a.rssi));

  List<ScannedDevice> get threats =>
      devices.where((d) => d.threatLevel == ThreatLevel.danger).toList();

  List<ScannedDevice> get wifiDevices =>
      devices.where((d) => d.type == DeviceType.wifi).toList();

  List<ScannedDevice> get bluetoothDevices => devices
      .where((d) =>
          d.type == DeviceType.bluetooth || d.type == DeviceType.ble)
      .toList();

  bool get isScanning => _isScanning;
  String get statusMessage => _statusMessage;
  int get wifiCount => wifiDevices.length;
  int get btCount => bluetoothDevices.length;
  int get threatCount => threats.length;

  // ── Permissions ────────────────────────────────────────────
  Future<bool> requestPermissions() async {
    final statuses = await [
      Permission.location,
      Permission.locationWhenInUse,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.nearbyWifiDevices,
    ].request();
    return statuses.values
        .every((s) => s.isGranted || s.isLimited);
  }

  // ── Start ──────────────────────────────────────────────────
  Future<void> startScan() async {
    final granted = await requestPermissions();
    if (!granted) {
      _statusMessage = 'Permissions denied — enable in Settings';
      notifyListeners();
      return;
    }

    _isScanning = true;
    _statusMessage = 'Scanning...';
    _devices.clear();
    notifyListeners();

    await _scanWifi();
    _startBLEScan();

    // Refresh WiFi every 6 seconds
    _wifiTimer =
        Timer.periodic(const Duration(seconds: 6), (_) => _scanWifi());
  }

  // ── WiFi ───────────────────────────────────────────────────
  Future<void> _scanWifi() async {
    try {
      final can = await WiFiScan.instance.canStartScan();
      if (can == CanStartScan.yes) {
        await WiFiScan.instance.startScan();
      }
      final results = await WiFiScan.instance.getScannedResults();
      for (final ap in results) {
        final id = 'wifi_${ap.bssid}';
        final existing = _devices[id];
        _devices[id] = ScannedDevice(
          id: id,
          name: ap.ssid.isEmpty ? '(Hidden Network)' : ap.ssid,
          type: DeviceType.wifi,
          rssi: ap.level,
          macAddress: ap.bssid,
          details: 'Ch ${_freqToChannel(ap.frequency)} · ${_parseSecurity(ap.capabilities)}',
          firstSeen: existing?.firstSeen ?? DateTime.now(),
          lastSeen: DateTime.now(),
          threatLevel: _assessWifiThreat(ap.ssid, ap.capabilities),
        );
      }
      notifyListeners();
    } catch (e) {
      debugPrint('WiFi scan error: $e');
    }
  }

  // ── BLE ────────────────────────────────────────────────────
  void _startBLEScan() {
    try {
      FlutterBluePlus.startScan(timeout: const Duration(seconds: 15));
      _bleSubscription =
          FlutterBluePlus.scanResults.listen((results) {
        for (final r in results) {
          final id = 'ble_${r.device.remoteId}';
          final existing = _devices[id];
          final rawName = r.device.platformName;
          final name = rawName.isEmpty
              ? 'UNKNOWN_${r.device.remoteId.toString().replaceAll(':', '').substring(0, 6).toUpperCase()}'
              : rawName;

          _devices[id] = ScannedDevice(
            id: id,
            name: name,
            type: r.advertisementData.connectable
                ? DeviceType.bluetooth
                : DeviceType.ble,
            rssi: r.rssi,
            macAddress: r.device.remoteId.toString(),
            details: _bleDetails(r.advertisementData),
            firstSeen: existing?.firstSeen ?? DateTime.now(),
            lastSeen: DateTime.now(),
            threatLevel: _assessBleThreat(name, r.advertisementData),
          );
        }
        notifyListeners();
      });

      // Restart BLE scan every 20s
      Timer.periodic(const Duration(seconds: 20), (_) {
        if (_isScanning) {
          FlutterBluePlus.startScan(
              timeout: const Duration(seconds: 15));
        }
      });
    } catch (e) {
      debugPrint('BLE scan error: $e');
    }
  }

  // ── Threat assessment ──────────────────────────────────────
  ThreatLevel _assessWifiThreat(String ssid, String caps) {
    if (ssid.isEmpty) return ThreatLevel.suspicious;
    if (!caps.contains('WPA')) return ThreatLevel.suspicious;
    return ThreatLevel.safe;
  }

  ThreatLevel _assessBleThreat(String name, AdvertisementData ad) {
    if (name.startsWith('UNKNOWN_')) return ThreatLevel.danger;
    if (!ad.connectable && ad.serviceUuids.isEmpty)
      return ThreatLevel.suspicious;
    return ThreatLevel.safe;
  }

  // ── Helpers ────────────────────────────────────────────────
  String _bleDetails(AdvertisementData ad) {
    if (ad.serviceUuids.isNotEmpty) {
      return '${ad.serviceUuids.length} service(s) · ${ad.connectable ? "Connectable" : "Non-connectable"}';
    }
    return ad.connectable ? 'Connectable' : 'Non-connectable · No services';
  }

  String _parseSecurity(String caps) {
    if (caps.contains('WPA3')) return 'WPA3';
    if (caps.contains('WPA2')) return 'WPA2';
    if (caps.contains('WPA')) return 'WPA';
    return 'Open';
  }

  int _freqToChannel(int freq) {
    if (freq >= 2412 && freq <= 2484) return (freq - 2412) ~/ 5 + 1;
    if (freq >= 5170 && freq <= 5825) return (freq - 5170) ~/ 5 + 34;
    return 0;
  }

  // ── Stop ───────────────────────────────────────────────────
  void stopScan() {
    _isScanning = false;
    _statusMessage = 'Scan stopped';
    _wifiTimer?.cancel();
    _bleSubscription?.cancel();
    try { FlutterBluePlus.stopScan(); } catch (_) {}
    notifyListeners();
  }

  void clearDevices() {
    _devices.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    stopScan();
    super.dispose();
  }
}
