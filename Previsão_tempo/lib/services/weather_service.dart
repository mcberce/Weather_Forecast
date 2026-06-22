import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/city_location_model.dart';
import '../models/weather_model.dart';

class WeatherService {
  Future<WeatherModel> fetchWeather({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'current': 'temperature_2m,relative_humidity_2m,wind_speed_10m',
      'daily': 'temperature_2m_max,temperature_2m_min',
      'forecast_days': '1',
      'timezone': 'auto',
    });

    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Nao foi possivel carregar a previsao do tempo.');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final current = data['current'] as Map<String, dynamic>?;
    final daily = data['daily'] as Map<String, dynamic>?;

    if (current == null || daily == null) {
      throw Exception('Resposta de clima invalida.');
    }

    final maxValues = (daily['temperature_2m_max'] as List<dynamic>? ?? []);
    final minValues = (daily['temperature_2m_min'] as List<dynamic>? ?? []);

    return WeatherModel(
      temperature: (current['temperature_2m'] as num).toDouble(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      minTemperature: maxValues.isNotEmpty
          ? (minValues.first as num).toDouble()
          : (current['temperature_2m'] as num).toDouble(),
      maxTemperature: maxValues.isNotEmpty
          ? (maxValues.first as num).toDouble()
          : (current['temperature_2m'] as num).toDouble(),
      humidity: (current['relative_humidity_2m'] as num).round(),
      updatedAt: DateTime.parse(current['time'] as String),
    );
  }

  Future<List<CityLocationModel>> searchCities({
    required String city,
    required String state,
  }) async {
    final query = [city.trim(), state.trim()]
        .where((value) => value.isNotEmpty)
        .join(', ');

    if (query.isEmpty) {
      return const [];
    }

    final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'format': 'jsonv2',
      'addressdetails': '1',
      'limit': '10',
      'q': query,
    });

    final response = await http.get(
      uri,
      headers: {
        'User-Agent': 'PrevisaoTempoApp/1.0',
        'Accept': 'application/json',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Nao foi possivel buscar a cidade.');
    }

    final decoded = jsonDecode(response.body) as List<dynamic>;
    final normalizedCity = _normalize(city);
    final normalizedState = _normalize(state);

    final results = decoded
        .map((item) => CityLocationModel.fromJson(item as Map<String, dynamic>))
        .where((item) {
      final itemCity = _normalize(item.city);
      final itemState = _normalize(item.state);
      final cityMatches = normalizedCity.isEmpty ||
          itemCity.contains(normalizedCity) ||
          normalizedCity.contains(itemCity);
      final stateMatches = normalizedState.isEmpty ||
          itemState.contains(normalizedState) ||
          normalizedState.contains(itemState);
      return cityMatches && stateMatches;
    }).toList();

    return results;
  }

  String _normalize(String value) {
    return value
        .toLowerCase()
        .trim()
        .replaceAll('á', 'a')
        .replaceAll('à', 'a')
        .replaceAll('ã', 'a')
        .replaceAll('â', 'a')
        .replaceAll('é', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ô', 'o')
        .replaceAll('õ', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ç', 'c');
  }
}