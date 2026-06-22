class LocationModel {
  const LocationModel({
    required this.latitude,
    required this.longitude,
    required this.city,
    required this.state,
    required this.country,
    required this.updatedAt,
  });

  final double latitude;
  final double longitude;
  final String city;
  final String state;
  final String country;
  final DateTime updatedAt;

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      city: (json['city'] as String? ?? '').trim(),
      state: (json['state'] as String? ?? '').trim(),
      country: (json['country'] as String? ?? '').trim(),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'city': city,
      'state': state,
      'country': country,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  bool isSameCoordinates(LocationModel other, {double threshold = 0.001}) {
    return (latitude - other.latitude).abs() < threshold &&
        (longitude - other.longitude).abs() < threshold &&
        city.toLowerCase() == other.city.toLowerCase() &&
        state.toLowerCase() == other.state.toLowerCase();
  }
}