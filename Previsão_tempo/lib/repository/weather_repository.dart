import 'package:geolocator/geolocator.dart';
import 'package:hive/hive.dart';

import '../models/city_location_model.dart';
import '../models/location_model.dart';
import '../models/weather_model.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';

abstract class WeatherRepositoryContract {
  Future<LocationModel?> getSavedLocation();

  Future<LocationModel> syncDeviceLocation();

  Future<LocationModel?> fallbackToSavedLocation();

  Future<WeatherModel> getWeatherForLocation(LocationModel location);

  Future<List<CityLocationModel>> searchCityAndState(String city, String state);

  Future<WeatherModel> getWeatherForCity(CityLocationModel cityLocation);
}

class WeatherRepository implements WeatherRepositoryContract {
  WeatherRepository({
    WeatherService? weatherService,
    LocationService? locationService,
    Box? storage,
  })  : _weatherService = weatherService ?? WeatherService(),
        _locationService = locationService ?? LocationService(),
        _storage = storage ?? Hive.box('app_storage');

  final WeatherService _weatherService;
  final LocationService _locationService;
  final Box _storage;

  static const String _locationKey = 'saved_location';

  @override
  Future<LocationModel?> getSavedLocation() async {
    final raw = _storage.get(_locationKey);
    if (raw is Map) {
      return LocationModel.fromJson(Map<String, dynamic>.from(raw));
    }
    return null;
  }

  @override
  Future<LocationModel> syncDeviceLocation() async {
    final Position position = await _locationService.getCurrentPosition();
    final currentLocation = await _locationService.reverseGeocode(position);
    final savedLocation = await getSavedLocation();

    if (savedLocation == null || !savedLocation.isSameCoordinates(currentLocation)) {
      await _storage.put(_locationKey, currentLocation.toJson());
    }

    return currentLocation;
  }

  @override
  Future<LocationModel?> fallbackToSavedLocation() {
    return getSavedLocation();
  }

  @override
  Future<WeatherModel> getWeatherForLocation(LocationModel location) {
    return _weatherService.fetchWeather(
      latitude: location.latitude,
      longitude: location.longitude,
    );
  }

  @override
  Future<List<CityLocationModel>> searchCityAndState(String city, String state) {
    return _weatherService.searchCities(city: city, state: state);
  }

  @override
  Future<WeatherModel> getWeatherForCity(CityLocationModel cityLocation) {
    return _weatherService.fetchWeather(
      latitude: cityLocation.latitude,
      longitude: cityLocation.longitude,
    );
  }
}