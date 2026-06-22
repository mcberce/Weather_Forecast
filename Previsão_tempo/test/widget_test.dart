// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:previsao_tempo/models/city_location_model.dart';
import 'package:previsao_tempo/models/location_model.dart';
import 'package:previsao_tempo/models/weather_model.dart';
import 'package:previsao_tempo/pages/home_page.dart';
import 'package:previsao_tempo/repository/weather_repository.dart';

class FakeWeatherRepository implements WeatherRepositoryContract {
  @override
  Future<LocationModel?> fallbackToSavedLocation() async {
    return LocationModel(
      latitude: -23.5505,
      longitude: -46.6333,
      city: 'Sao Paulo',
      state: 'SP',
      country: 'Brasil',
      updatedAt: DateTime(2026),
    );
  }

  @override
  Future<WeatherModel> getWeatherForCity(CityLocationModel cityLocation) async {
    return WeatherModel(
      temperature: 24,
      windSpeed: 10,
      minTemperature: 19,
      maxTemperature: 28,
      humidity: 72,
      updatedAt: DateTime(2026),
    );
  }

  @override
  Future<WeatherModel> getWeatherForLocation(LocationModel location) async {
    return WeatherModel(
      temperature: 25,
      windSpeed: 8,
      minTemperature: 20,
      maxTemperature: 30,
      humidity: 68,
      updatedAt: DateTime(2026),
    );
  }

  @override
  Future<LocationModel?> getSavedLocation() async {
    return LocationModel(
      latitude: -23.5505,
      longitude: -46.6333,
      city: 'Sao Paulo',
      state: 'SP',
      country: 'Brasil',
      updatedAt: DateTime(2026),
    );
  }

  @override
  Future<List<CityLocationModel>> searchCityAndState(String city, String state) async {
    return [
      const CityLocationModel(
        city: 'Sao Paulo',
        state: 'SP',
        country: 'Brasil',
        latitude: -23.5505,
        longitude: -46.6333,
        displayName: 'Sao Paulo, SP, Brasil',
      ),
    ];
  }

  @override
  Future<LocationModel> syncDeviceLocation() async {
    return LocationModel(
      latitude: -23.5505,
      longitude: -46.6333,
      city: 'Sao Paulo',
      state: 'SP',
      country: 'Brasil',
      updatedAt: DateTime(2026),
    );
  }
}

void main() {
  testWidgets('smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomePage(repository: FakeWeatherRepository()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Previsao do Tempo'), findsOneWidget);
  });
}
