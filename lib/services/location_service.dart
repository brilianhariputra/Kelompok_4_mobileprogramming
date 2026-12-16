import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

enum LocationStatus { found, denied, permanentlyDenied, serviceOff, error }

class LocationResult {
  const LocationResult(
    this.status, {
    this.latitude,
    this.longitude,
    this.address,
  });

  final LocationStatus status;
  final double? latitude;
  final double? longitude;
  final String? address;
}

/// Mengambil koordinat GPS lalu mengubahnya menjadi alamat (reverse geocoding).
class LocationService {
  Future<LocationResult> getCurrent() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return const LocationResult(LocationStatus.serviceOff);
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        return const LocationResult(LocationStatus.permanentlyDenied);
      }
      if (permission == LocationPermission.denied) {
        return const LocationResult(LocationStatus.denied);
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      final address = await _reverseGeocode(
        position.latitude,
        position.longitude,
      );
      return LocationResult(
        LocationStatus.found,
        latitude: position.latitude,
        longitude: position.longitude,
        address: address,
      );
    } catch (_) {
      return const LocationResult(LocationStatus.error);
    }
  }

  /// Memakai OpenStreetMap Nominatim (gratis, tanpa API key).
  Future<String?> _reverseGeocode(double lat, double lng) async {
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
        'format': 'jsonv2',
        'lat': '$lat',
        'lon': '$lng',
        'zoom': '18',
        'accept-language': 'id',
      });
      final response = await http
          .get(
            uri,
            headers: kIsWeb ? <String, String>{} : {'User-Agent': 'SIMKAS-Student-App/1.0'},
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body);
      final name = data is Map ? data['display_name'] as String? : null;
      if (name == null || name.isEmpty) return null;
      return name.split(', ').take(4).join(', ');
    } catch (_) {
      return null;
    }
  }

  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }

  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }
}
