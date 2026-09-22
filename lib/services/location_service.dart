import 'dart:async';
import 'package:battery_plus/battery_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LocationStatus {
  final bool mySharing;
  final double? myLat;
  final double? myLng;
  final bool partnerSharing;
  final double? partnerLat;
  final double? partnerLng;
  final int? partnerBattery;

  LocationStatus({
    required this.mySharing,
    this.myLat,
    this.myLng,
    required this.partnerSharing,
    this.partnerLat,
    this.partnerLng,
    this.partnerBattery,
  });

  double? get distanceMiles {
    if (myLat == null || myLng == null || partnerLat == null || partnerLng == null) {
      return null;
    }
    final meters = Geolocator.distanceBetween(myLat!, myLng!, partnerLat!, partnerLng!);
    return meters / 1609.34;
  }
}

class LocationService {
  static Timer? _updateTimer;
  static final Battery _battery = Battery();

  static Future<LocationStatus> getStatus() async {
    final response = await Supabase.instance.client.rpc('get_location_status');
    final row = (response as List).first as Map<String, dynamic>;

    return LocationStatus(
      mySharing: row['my_sharing'] as bool? ?? false,
      myLat: (row['my_lat'] as num?)?.toDouble(),
      myLng: (row['my_lng'] as num?)?.toDouble(),
      partnerSharing: row['partner_sharing'] as bool? ?? false,
      partnerLat: (row['partner_lat'] as num?)?.toDouble(),
      partnerLng: (row['partner_lng'] as num?)?.toDouble(),
      partnerBattery: row['partner_battery'] as int?,
    );
  }

  static Future<bool> requestPermissionAndEnable() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      return false;
    }

    await _pushCurrentLocation();
    startPeriodicUpdates();
    return true;
  }

  /// Call this every time Home loads. If sharing is already on, this
  /// silently pushes a fresh location + battery reading right away,
  /// instead of waiting for the next 1-minute timer tick.
  static Future<void> ensureFreshLocation() async {
    var permission = await Geolocator.checkPermission();
    final alreadyGranted = permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;

    if (!alreadyGranted) return; // don't prompt here — only refresh if already allowed

    try {
      await _pushCurrentLocation();
      startPeriodicUpdates();
    } catch (_) {
      // Fail quietly — this is a background refresh, not a user-initiated action
    }
  }

  static Future<void> _pushCurrentLocation() async {
    final position = await Geolocator.getCurrentPosition();
    final batteryLevel = await _battery.batteryLevel;

    await Supabase.instance.client.rpc('update_my_location', params: {
      'lat': position.latitude,
      'lng': position.longitude,
      'battery': batteryLevel,
    });
  }

  static void startPeriodicUpdates() {
    _updateTimer?.cancel();
    _updateTimer = Timer.periodic(const Duration(minutes: 1), (_) => _pushCurrentLocation());
  }

  static void stopPeriodicUpdates() {
    _updateTimer?.cancel();
    _updateTimer = null;
  }
}