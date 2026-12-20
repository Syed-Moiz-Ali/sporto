import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../../../../tournaments/presentation/screens/venue_location_picker_screen.dart';
import '../../../application/booking_models.dart';

/// Device-location and place-search sources for the booking location screen.
///
/// Injected into `BookingLocationScreen` so widget tests never touch real
/// GPS, permissions or the Google Maps UI.
abstract class BookingLocationService {
  /// Resolves the device's current position into a displayable [Location].
  ///
  /// Returns null when location permission is denied (the screen shows the
  /// permission message); a location is never invented.
  Future<Location?> currentLocation();

  /// Opens the Google Maps place search and returns the chosen [Location],
  /// or null when the user cancels without selecting anything.
  Future<Location?> searchPlaces(BuildContext context);
}

/// Real [BookingLocationService]: geolocator for the device fix, Google
/// Places for search, Google Geocoding for the reverse lookup.
class GoogleMapsBookingLocationService implements BookingLocationService {
  const GoogleMapsBookingLocationService();

  // Same Maps API key the tournaments venue picker uses (duplicated on
  // purpose: it is one small HTTP call and extracting it would churn that
  // screen). If the key is restricted, reverse geocoding falls back to the
  // coordinate label below instead of failing the flow.
  static const _googleMapsApiKey = 'AIzaSyBl0Pm1-cZM3-IdYhEkmEQ2A4XxSJpIRdQ';
  static const _requestTimeout = Duration(seconds: 10);

  @override
  Future<Location?> currentLocation() async {
    if (!await _ensurePermission()) return null;
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
    final address =
        await _reverseGeocode(position.latitude, position.longitude);
    // Honest fallback: coordinates instead of an invented place name.
    final text = address ??
        '${position.latitude.toStringAsFixed(5)}, '
            '${position.longitude.toStringAsFixed(5)}';
    return _toLocation(text, id: 'current');
  }

  @override
  Future<Location?> searchPlaces(BuildContext context) async {
    final selection = await Navigator.of(context).push<VenueLocationSelection>(
      MaterialPageRoute(builder: (_) => const VenueLocationPickerScreen()),
    );
    if (selection == null) return null;
    return _toLocation(selection.address, id: 'maps');
  }

  /// True when location can be read; asks once when the user has not decided.
  Future<bool> _ensurePermission() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  /// Maps a free-text address to the booking [Location]: the first segment
  /// is the venue headline, the full text stays available for display.
  static Location _toLocation(String address, {required String id}) {
    final segments = address
        .split(',')
        .map((segment) => segment.trim())
        .where((segment) => segment.isNotEmpty)
        .toList(growable: false);
    return Location(
      id: id,
      venue: segments.isEmpty ? address : segments.first,
      area: address.trim(),
    );
  }

  /// Coordinates -> formatted address, or null when the lookup fails.
  ///
  /// Uses `package:http` (not `dart:io` HttpClient) so the same code runs on
  /// Flutter web and mobile.
  Future<String?> _reverseGeocode(double latitude, double longitude) async {
    try {
      final uri = Uri.https('maps.googleapis.com', '/maps/api/geocode/json', {
        'latlng': '$latitude,$longitude',
        'key': _googleMapsApiKey,
      });
      final response = await http.get(uri).timeout(_requestTimeout);
      if (response.statusCode < 200 || response.statusCode >= 300) return null;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return null;
      final results = decoded['results'];
      if (results is! List || results.isEmpty) return null;
      final first = results.first;
      if (first is! Map<String, dynamic>) return null;
      final address = first['formatted_address']?.toString().trim() ?? '';
      return address.isEmpty ? null : address;
    } catch (_) {
      return null;
    }
  }
}
