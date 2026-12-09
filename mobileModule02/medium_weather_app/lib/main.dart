import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import 'currently.dart';
import 'today.dart';
import 'weekly.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _themeMode =
        WidgetsBinding.instance.platformDispatcher.platformBrightness ==
            Brightness.dark
        ? ThemeMode.dark
        : ThemeMode.light;
  }

  void onToggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark
          ? ThemeMode.light
          : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather_app',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xffbb86fc)),
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xffbb86fc),
          brightness: Brightness.dark,
        ),
      ),
      themeMode: _themeMode,
      home: MyHomePage(
        title: 'weather_app',
        themeMode: _themeMode,
        onToggleTheme: onToggleTheme,
      ),
    );
  }
}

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

class Tabs {
  final String label;
  final IconData icon;
  final Widget widget;

  Tabs(this.label, this.icon, this.widget);
}

class City {
  final String name;
  final String? state;
  final String country;
  final double lat;
  final double lon;

  City({
    required this.name,
    this.state,
    required this.country,
    required this.lat,
    required this.lon,
  });

  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      name: json['name'] as String,
      state: json['state'] as String?, // puede ser null
      country: json['country'] as String,
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
    );
  }

  String get displayName {
    final region = state ?? '';
    return region.isEmpty ? '$name, $country' : '$name, $region, $country';
  }
}

class _MyHomePageState extends State<MyHomePage>
    with SingleTickerProviderStateMixin {
  String _city = '';
  dynamic _data;
  List<Tabs> get _tabs => [
    Tabs('Currently', Icons.schedule, Currently(city: _city, data: _data)),
    Tabs('Today', Icons.today, Today(city: _city, data: _data)),
    Tabs('Weekly', Icons.date_range, Weekly(city: _city, data: _data)),
  ];

  late final TabController _tabController;
  final SearchController _searchController = SearchController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetchLocation());
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  static const _apiKey = String.fromEnvironment('OWM_API_KEY');
  /* Gps*/

  Future<Position> _askForPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) throw Exception('Location services are disabled');
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw Exception('Location permission are denied');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permission are permanently denied');
    }
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  bool _isLoadingLocation = false; //to avoid button spamming

  Future<void> _fetchLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });
    try {
      final position = await _askForPosition();
      if (_apiKey.isEmpty) {
        throw Exception(
          'OWM_API_KEY not set. Run with --dart-define=OWM_API_KEY=...',
        );
      }

      final uri = Uri.parse(
        'https://api.openweathermap.org/geo/1.0/reverse'
        '?lat=${position.latitude}&lon=${position.longitude}&limit=1&appid=$_apiKey',
      );

      final response = await http.get(uri);
      if (response.statusCode != 200) {
        throw Exception('Geocoding failed (${response.statusCode})');
      }

      final List<dynamic> data = jsonDecode(response.body);
      final city = data
          .map((e) => City.fromJson(e as Map<String, dynamic>))
          .toList();
      if (city.isEmpty) {
        throw Exception('Could not resolve a name for your location.');
      }
      _loadWeatherByCoordinates(
        position.latitude,
        position.longitude,
        city.first.displayName,
      );
      // setState(() {
      //   _city =
      //       '${position.latitude.toStringAsFixed(4)}, '
      //       '${position.longitude.toStringAsFixed(4)}';
      // });
    } catch (e) {
      if (e.toString().contains('OWM_API_KEY')) {
        _setSearchError(_friendlyError(e));
      } else {
        final message = e.toString().replaceFirst('Exception: ', '');
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(message)));
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingLocation = false;
        });
      }
    }
  }

  /* Gps end*/

  Future<List<City>> _searchCities(String query) async {
    if (_apiKey.isEmpty) {
      throw Exception('API key not configured. Restart with --dart-define.');
    }
    if (query.isEmpty) return [];
    if (query.length > 100) {
      throw Exception('Search term is too long.');
    }

    final uri = Uri.parse(
      'https://api.openweathermap.org/geo/1.0/direct'
      '?q=$query&limit=5&appid=$_apiKey',
    );

    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Geocoding failed (${response.statusCode})');
    }

    final List<dynamic> data = jsonDecode(response.body);
    return data.map((e) => City.fromJson(e as Map<String, dynamic>)).toList();
  }

  /* Suggestions*/
  Timer? _debounceTimer; //for recursive suggestion

  Future<List<City>> _debouncedSearch(String query) {
    _debounceTimer?.cancel();
    final completer = Completer<List<City>>();

    _debounceTimer = Timer(const Duration(milliseconds: 400), () async {
      try {
        final result = await _searchCities(query);
        if (!completer.isCompleted) completer.complete(result);
      } catch (e, st) {
        if (!completer.isCompleted) completer.completeError(e, st);
      }
    });

    return completer.future;
  }

  /* Suggestions end*/

  /* Search*/

  Future<void> _searchByText(String text) async {
    if (text.trim().isEmpty) return;

    try {
      final cities = await _searchCities(text.trim());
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
      final uri = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather'
        '?lat=$lat&lon=$lon&appid=$_apiKey&units=metric',
      );

      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw Exception('Weather request failed (${response.statusCode})');
      }
      _data = jsonDecode(response.body);
      _setSearchError(null);
      // Aquí puedes guardar la temperatura, descripción, etc.
      // Por ahora, el requisito solo pide mostrar el clima, así que
      // podrías guardar un String con la info y pasarlo a los tabs.
    } on TimeoutException {
      _setSearchError('Request timed out. Check your connection.');
    } on http.ClientException {
      _setSearchError('Connection failed. Check your internet.');
    } catch (e) {
      _setSearchError(_friendlyError(e));
    }
  }

  /* Data end*/

  /* Error management*/

  String? _searchError;

  void _setSearchError(String? message) {
    if (_searchError == message) return; // dedup: for not spamming setState
    setState(() => _searchError = message);
  }

  String _friendlyError(Object e) {
    final s = e.toString();
    return s.startsWith('Exception: ') ? s.substring('Exception: '.length) : s;
  }

  String _lastSubmittedText = '';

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
              final cities = await _debouncedSearch(query);
              _searchError = null;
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
        actions: [
          Tooltip(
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
                  child: const Text('RETRY'),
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
