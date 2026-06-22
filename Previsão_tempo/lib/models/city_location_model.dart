class CityLocationModel {
  const CityLocationModel({
    required this.city,
    required this.state,
    required this.country,
    required this.latitude,
    required this.longitude,
    required this.displayName,
  });

  final String city;
  final String state;
  final String country;
  final double latitude;
  final double longitude;
  final String displayName;

  factory CityLocationModel.fromJson(Map<String, dynamic> json) {
    final address = (json['address'] as Map<String, dynamic>?) ?? {};
    final city = _firstNonEmpty([
      address['city'],
      address['town'],
      address['village'],
      address['municipality'],
      address['hamlet'],
    ]);

    return CityLocationModel(
      city: city,
      state: (address['state'] as String? ?? '').trim(),
      country: (address['country'] as String? ?? '').trim(),
      latitude: double.parse(json['lat'].toString()),
      longitude: double.parse(json['lon'].toString()),
      displayName: (json['display_name'] as String? ?? '').trim(),
    );
  }

  static String _firstNonEmpty(List<dynamic> values) {
    for (final value in values) {
      final text = value?.toString().trim() ?? '';
      if (text.isNotEmpty) {
        return text;
      }
    }
    return '';
  }
}