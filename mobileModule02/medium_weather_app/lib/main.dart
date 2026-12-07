import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';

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

class _MyHomePageState extends State<MyHomePage>
    with SingleTickerProviderStateMixin {
  String _city = '';
  List<Tabs> get _tabs => [
    Tabs('Currently', Icons.schedule, Currently(city: _city)),
    Tabs('Today', Icons.today, Today(city: _city)),
    Tabs('Weekly', Icons.date_range, Weekly(city: _city)),
  ];

  late final TabController _tabController;
  final SearchController _searchController = SearchController();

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

  bool _isLoadingLocation = false;

  Future<void> _fetchLocation() async {
    setState(() {
      _isLoadingLocation = true;
    });
    try {
      final position = await _askForPosition();
      setState(() {
        _city =
            '${position.latitude.toStringAsFixed(4)}, '
            '${position.longitude.toStringAsFixed(4)}';
      });
    } on Exception catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      setState(() {
        _isLoadingLocation = false;
      });
    }
  }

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

  List<String> cities = ['Barcelona', 'Madrid', 'Paris', 'London'];
  void _loadWeather(String c) {
    setState(() {
      _city = c;
    });
  }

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
            _loadWeather(value);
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
                _loadWeather(value);
              },
              leading: const Icon(Icons.search),
            );
          },
          suggestionsBuilder:
              (BuildContext context, SearchController controller) {
                final query = controller.text.toLowerCase();

                if (query.isEmpty) {
                  return [];
                }
                return cities
                    .where((c) => c.toLowerCase().contains(query))
                    .map(
                      (c) => ListTile(
                        title: Text(c),
                        onTap: () {
                          controller.closeView(c);
                          _loadWeather(c);
                        },
                      ),
                    )
                    .toList();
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
      body: TabBarView(
        controller: _tabController,
        children: [for (final tab in _tabs) tab.widget],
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
