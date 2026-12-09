import 'package:material_ui/material_ui.dart';

import '../models/tabs.dart';
import '../models/current_weather.dart';
import '../models/forecast_slot.dart';
import '../models/daily_forecast.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';
import '../utils/debouncer.dart';
import '../utils/forecast_aggregator.dart';
import 'currently.dart';
import 'today.dart';
import 'weekly.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({
    super.key,
    required this.title,
    required this.themeMode,
    required this.onToggleTheme,
  });

  final String title;
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage>
    with SingleTickerProviderStateMixin {
  static const _apiKey = String.fromEnvironment('OWM_API_KEY');
  late final TabController _tabController;
  final SearchController _searchController = SearchController();
  late final WeatherService _weatherService;
  final LocationService _locationService = LocationService();
  final Debouncer _debouncer = Debouncer();

  String _city = '';
  CurrentWeather? _current;
  List<ForecastSlot>? _today;
  List<DailyForecast>? _weekly;
  String? _searchError; //for permanent error
  String _lastSubmittedText = ''; //to return last search
  bool _isLoadingLocation = false; //to avoid button spamming

  List<Tabs> get _tabs => [
    Tabs('Currently', Icons.schedule, Currently(city: _city, data: _current)),
    Tabs('Today', Icons.today, Today(city: _city, data: _today)),
    Tabs('Weekly', Icons.date_range, Weekly(city: _city, data: _weekly)),
  ];

  @override
  void initState() {
    super.initState();
    _weatherService = WeatherService(apiKey: _apiKey);
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchLocation());
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchLocation() async {
    if (_isLoadingLocation) return;
    setState(() => _isLoadingLocation = true);
    try {
      final position = await _locationService.askForPosition();
      final city = await _weatherService.reverseGeocode(
        position.latitude,
        position.longitude,
      );
      await _loadWeatherByCoordinates(
        position.latitude,
        position.longitude,
        city.displayName,
      );
    } catch (e) {
      _handleError(e);
    } finally {
      if (mounted) setState(() => _isLoadingLocation = false);
    }
  }

  /* Search*/

  Future<void> _searchByText(String text) async {
    final query = text.trim();
    if (query.isEmpty) return;

    try {
      final cities = await _weatherService.searchCities(query);
      if (cities.isEmpty) {
        _setSearchError('City not found: "${text.trim()}"');
        return;
      }
      _setSearchError(null);
      final city = cities.first;
      await _loadWeatherByCoordinates(city.lat, city.lon, city.displayName);
    } catch (e) {
      _setSearchError(_friendlyError(e));
    }
  }

  /* Search end*/

  /* Data*/

  Future<void> _loadWeatherByCoordinates(
    double lat,
    double lon,
    String label,
  ) async {
    if (!mounted) return;
    setState(() => _city = label);
    _lastSubmittedText = _city;
    try {
      final current = await _weatherService.getCurrentWeather(lat, lon);
      final slots = await _weatherService.getForecast(lat, lon);
      if (!mounted) return;
      setState(() {
        _current = current;
        _today = ForecastAggregator.next24h(slots);
        _weekly = ForecastAggregator.byDay(slots);
      });
      _setSearchError(null);
    } catch (e) {
      // handleError(e);
      _setSearchError(_friendlyError(e));
    }
  }

  /* Data end*/

  /* Error management*/

  void _handleError(Object e) {
    final msg = e.toString().replaceFirst('Exception: ', '');
    _setSearchError(msg);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  void _setSearchError(String? message) {
    if (_searchError == message) return; // dedup: for not spamming setState
    setState(() => _searchError = message);
  }

  String _friendlyError(Object e) {
    final s = e.toString();
    return s.startsWith('Exception: ') ? s.substring('Exception: '.length) : s;
  }

  /*Error management end*/

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        toolbarHeight: kToolbarHeight + 24,
        title: SearchAnchor(
          searchController: _searchController,
          enableTapHandling: false,
          shrinkWrap: true,
          viewConstraints: const BoxConstraints(maxHeight: 320),
          viewOnSubmitted: (value) {
            _searchByText(value);
            _searchController.closeView(value);
          },
          builder: (BuildContext context, SearchController controller) {
            return SearchBar(
              controller: controller,
              padding: const WidgetStatePropertyAll<EdgeInsets>(
                EdgeInsets.symmetric(horizontal: 16.0),
              ),
              onTap: () {
                controller.openView();
              },
              onChanged: (value) {
                controller.openView();
              },
              onSubmitted: (value) {
                controller.closeView(value);
                _searchByText(value);
              },
              leading: const Icon(Icons.search),
            );
          },
          suggestionsBuilder: (context, controller) async {
            final query = controller.text.trim();

            if (query.isEmpty) {
              return [];
            }

            try {
              final cities = await _debouncer.run(
                () => _weatherService.searchCities(query),
              );
              _setSearchError(null);
              return cities.map((city) {
                return ListTile(
                  title: Text(city.displayName),
                  subtitle: Text('${city.lat}, ${city.lon}'),
                  onTap: () {
                    controller.closeView(city.name);
                    _loadWeatherByCoordinates(
                      city.lat,
                      city.lon,
                      city.displayName,
                    );
                  },
                );
              }).toList();
            } catch (e) {
              _setSearchError(_friendlyError(e));
              return [];
            }
          },
        ),
        leading: Tooltip(
          message: 'Geolocation',
          child: IconButton(
            onPressed: _isLoadingLocation ? null : _fetchLocation,
            icon: _isLoadingLocation
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.location_on),
          ),
        ),
        actions: [
          Tooltip(
            message: 'Change brightness mode',
            child: IconButton(
              isSelected: widget.themeMode == ThemeMode.dark,
              onPressed: widget.onToggleTheme,
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) =>
                    RotationTransition(turns: animation, child: child),
                child: Icon(Icons.wb_sunny_outlined, key: const Key('sun')),
              ),
              selectedIcon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) =>
                    RotationTransition(turns: animation, child: child),
                child: Icon(
                  Icons.brightness_2_outlined,
                  key: const Key('moon'),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_searchError != null)
            MaterialBanner(
              leading: const Icon(Icons.error_outline),
              content: Text(_searchError!),
              actions: [
                TextButton(
                  onPressed: () => _searchByText(_lastSubmittedText),
                  child: const Text('Go back'),
                ),
              ],
            ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [for (final tab in _tabs) tab.widget],
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        child: TabBar(
          controller: _tabController,
          tabs: [
            for (final tab in _tabs) Tab(icon: Icon(tab.icon), text: tab.label),
          ],
        ),
      ),
    );
  }
}
