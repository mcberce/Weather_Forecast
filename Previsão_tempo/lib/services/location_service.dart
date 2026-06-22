import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../models/location_model.dart';

class LocationService {
  Future<Position> getCurrentPosition() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Serviço de localização desativado.');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception('Permissão de localização negada.');
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Permissão de localização negada permanentemente.');
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );
  }

  Future<LocationModel> reverseGeocode(Position position) async {
    final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'format': 'jsonv2',
      'lat': position.latitude.toString(),
      'lon': position.longitude.toString(),
      'addressdetails': '1',
    });

    final response = await http.get(
      uri,
      headers: {
        'User-Agent': 'PrevisaoTempoApp/1.0',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Nao foi possivel identificar a localizacao.');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final address = (data['address'] as Map<String, dynamic>?) ?? {};

    return LocationModel(
      latitude: position.latitude,
      longitude: position.longitude,
      city: _pickCity(address),
      state: (address['state'] as String? ?? '').trim(),
      country: (address['country'] as String? ?? '').trim(),
      updatedAt: DateTime.now(),
    );
  }

  String _pickCity(Map<String, dynamic> address) {
    final candidates = [
      address['city'],
      address['town'],
      address['village'],
      address['municipality'],
      address['hamlet'],
      address['county'],
    ];

    for (final candidate in candidates) {
      final text = candidate?.toString().trim() ?? '';
      if (text.isNotEmpty) {
        return text;
      }
    }

    return 'Localizacao atual';
  }
}