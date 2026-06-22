class WeatherModel {
  const WeatherModel({
    required this.temperature,
    required this.windSpeed,
    required this.minTemperature,
    required this.maxTemperature,
    required this.humidity,
    required this.updatedAt,
  });

  final double temperature;
  final double windSpeed;
  final double minTemperature;
  final double maxTemperature;
  final int humidity;
  final DateTime updatedAt;

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      temperature: (json['temperature'] as num).toDouble(),
      windSpeed: (json['windSpeed'] as num).toDouble(),
      minTemperature: (json['minTemperature'] as num).toDouble(),
      maxTemperature: (json['maxTemperature'] as num).toDouble(),
      humidity: (json['humidity'] as num).round(),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'temperature': temperature,
      'windSpeed': windSpeed,
      'minTemperature': minTemperature,
      'maxTemperature': maxTemperature,
      'humidity': humidity,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}