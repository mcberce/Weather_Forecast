import 'package:flutter/material.dart';

import '../models/city_location_model.dart';
import '../models/location_model.dart';
import '../models/weather_model.dart';
import '../repository/weather_repository.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.repository});

  final WeatherRepositoryContract? repository;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  late final WeatherRepositoryContract _repository;

  LocationModel? _currentLocation;
  WeatherModel? _currentWeather;
  WeatherModel? _selectedWeather;
  CityLocationModel? _selectedCity;
  List<CityLocationModel> _searchResults = [];
  bool _isLoading = true;
  bool _isSearching = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? WeatherRepository();
    _loadStartupWeather();
  }

  @override
  void dispose() {
    _cityController.dispose();
    _stateController.dispose();
    super.dispose();
  }

  Future<void> _loadStartupWeather() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      LocationModel? location;
      try {
        location = await _repository.syncDeviceLocation();
      } catch (_) {
        location = await _repository.fallbackToSavedLocation();
      }

      if (location == null) {
        throw Exception('Nenhuma localizacao disponivel.');
      }

      final weather = await _repository.getWeatherForLocation(location);

      if (!mounted) {
        return;
      }

      setState(() {
        _currentLocation = location;
        _currentWeather = weather;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _searchCity() async {
    FocusScope.of(context).unfocus();

    final city = _cityController.text.trim();
    final state = _stateController.text.trim();

    if (city.isEmpty || state.isEmpty) {
      setState(() {
        _errorMessage = 'Informe cidade e estado para a busca.';
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _errorMessage = null;
      _searchResults = [];
      _selectedWeather = null;
      _selectedCity = null;
    });

    try {
      final results = await _repository.searchCityAndState(city, state);
      if (!mounted) {
        return;
      }

      setState(() {
        _searchResults = results;
        if (results.isEmpty) {
          _errorMessage = 'Nenhuma cidade encontrada com esses filtros.';
        }
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSearching = false;
        });
      }
    }
  }

  Future<void> _selectCity(CityLocationModel cityLocation) async {
    setState(() {
      _selectedCity = cityLocation;
      _selectedWeather = null;
      _errorMessage = null;
    });

    try {
      final weather = await _repository.getWeatherForCity(cityLocation);
      if (!mounted) {
        return;
      }

      setState(() {
        _selectedWeather = weather;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F4C81), Color(0xFF1E88E5), Color(0xFFE3F2FD)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : RefreshIndicator(
                  onRefresh: _loadStartupWeather,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(context),
                        const SizedBox(height: 16),
                        if (_errorMessage != null) _buildMessageCard(_errorMessage!),
                        if (_currentLocation != null && _currentWeather != null)
                          _buildWeatherCard(
                            title: 'Clima da localização atual',
                            locationLabel: _formatLocation(_currentLocation!),
                            weather: _currentWeather!,
                          ),
                        const SizedBox(height: 16),
                        _buildSearchCard(),
                        if (_searchResults.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          _buildSearchResults(),
                        ],
                        if (_selectedCity != null && _selectedWeather != null) ...[
                          const SizedBox(height: 16),
                          _buildWeatherCard(
                            title: 'Clima da cidade escolhida',
                            locationLabel: _selectedCity!.displayName,
                            weather: _selectedWeather!,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Previsao do Tempo',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Localizacao salva ao iniciar, clima em tempo real e busca por cidade e estado.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.white.withValues(alpha: 0.9),
              ),
        ),
      ],
    );
  }

  Widget _buildMessageCard(String message) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        message,
        style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _buildWeatherCard({
    required String title,
    required String locationLabel,
    required WeatherModel weather,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F4C81),
                ),
          ),
          const SizedBox(height: 6),
          Text(locationLabel, style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 18),
          Text(
            '${weather.temperature.toStringAsFixed(1)}°C',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F4C81),
                ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildMetricCard('Velocidade do vento', '${weather.windSpeed.toStringAsFixed(1)} km/h'),
              _buildMetricCard('Minima do dia', '${weather.minTemperature.toStringAsFixed(1)}°C'),
              _buildMetricCard('Maxima do dia', '${weather.maxTemperature.toStringAsFixed(1)}°C'),
              _buildMetricCard('Humidade do ar', '${weather.humidity}%'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String label, String value) {
    return Container(
      width: 155,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF4FF),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              color: Color(0xFF0F4C81),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Buscar cidade',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F4C81),
                ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _cityController,
            decoration: const InputDecoration(
              labelText: 'Cidade',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _stateController,
            decoration: const InputDecoration(
              labelText: 'Estado',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _isSearching ? null : _searchCity,
              child: _isSearching
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text('Pesquisar cidade'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchResults() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Resultados encontrados',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF0F4C81),
                ),
          ),
          const SizedBox(height: 12),
          ..._searchResults.map(
            (city) => Card(
              elevation: 0,
              color: const Color(0xFFF5FAFF),
              child: ListTile(
                title: Text(city.city.isEmpty ? city.displayName : city.city),
                subtitle: Text('${city.state} • ${city.country}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _selectCity(city),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatLocation(LocationModel location) {
    final parts = [location.city, location.state, location.country]
        .where((part) => part.trim().isNotEmpty)
        .toList();
    return parts.join(' • ');
  }
}