enum DeviceType { wifi, bluetooth, ble, unknown }
enum ThreatLevel { safe, suspicious, danger }

class ScannedDevice {
  final String id;
  final String name;
  final DeviceType type;
  final int rssi; // signal strength in dBm
  final String? macAddress;
  final String? details;
  final DateTime firstSeen;
  DateTime lastSeen;
  ThreatLevel threatLevel;

  ScannedDevice({
    required this.id,
    required this.name,
    required this.type,
    required this.rssi,
    this.macAddress,
    this.details,
    required this.firstSeen,
    required this.lastSeen,
    this.threatLevel = ThreatLevel.safe,
  });

  // Estimated distance from RSSI (meters)
  double get estimatedDistance {
    const txPower = -59;
    if (rssi == 0) return -1;
    final ratio = rssi * 1.0 / txPower;
    if (ratio < 1.0) return ratio.abs();
    return (0.89976 * (ratio * ratio * ratio) + 7.7095 * ratio + 0.111).abs();
  }

  String get distanceLabel {
    final d = estimatedDistance;
    if (d < 0) return '— m';
    if (d < 1) return '<1 m';
    return '${d.toStringAsFixed(1)} m';
  }

  // 0–5 bars
  int get signalBars {
    if (rssi >= -50) return 5;
    if (rssi >= -60) return 4;
    if (rssi >= -70) return 3;
    if (rssi >= -80) return 2;
    return 1;
  }

  String get typeLabel {
    switch (type) {
      case DeviceType.wifi: return 'WiFi';
      case DeviceType.bluetooth: return 'Bluetooth';
      case DeviceType.ble: return 'BLE';
      case DeviceType.unknown: return 'Unknown';
    }
  }

  String get icon {
    if (threatLevel == ThreatLevel.danger) return '⚠️';
    switch (type) {
      case DeviceType.wifi: return '📶';
      case DeviceType.bluetooth: return '🎧';
      case DeviceType.ble: return '🏷️';
      case DeviceType.unknown: return '❓';
    }
  }

  ScannedDevice copyWith({ThreatLevel? threatLevel, DateTime? lastSeen, int? rssi}) {
    return ScannedDevice(
      id: id,
      name: name,
      type: type,
      rssi: rssi ?? this.rssi,
      macAddress: macAddress,
      details: details,
      firstSeen: firstSeen,
      lastSeen: lastSeen ?? this.lastSeen,
      threatLevel: threatLevel ?? this.threatLevel,
    );
  }
}
