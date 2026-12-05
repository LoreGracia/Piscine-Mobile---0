import 'package:material_ui/material_ui.dart';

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

class _MyHomePageState extends State<MyHomePage> {
  int i = 0;

  final List<Tabs> _tabs = [
    Tabs('Currently', Icons.schedule, const Currently()),
    Tabs('Today', Icons.today, const Today()),
    Tabs('Weekly', Icons.date_range, const Weekly()),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        toolbarHeight: kToolbarHeight + 16.0,
        title: SearchAnchor(
          enableTapHandling: false,
          builder: (BuildContext context, SearchController controller) {
            return SearchBar(
              controller: controller,
              padding: const WidgetStatePropertyAll<EdgeInsets>(
                EdgeInsets.symmetric(horizontal: 16.0),
              ),
              onTap: () {
                controller.openView();
              },
              onChanged: (_) {
                controller.openView();
              },
              leading: const Icon(Icons.search),
              trailing: <Widget>[
                Tooltip(
                  message: 'Geolocation',
                  child: IconButton(
                    isSelected: null,
                    onPressed: null,
                    icon: const Icon(Icons.location_on),
                  ),
                ),
              ],
            );
          },
          suggestionsBuilder:
              (BuildContext context, SearchController controller) {
                return List<ListTile>.generate(5, (int index) {
                  final String item = 'item $index';
                  return ListTile(
                    title: Text(item),
                    onTap: () {
                      setState(() {
                        controller.closeView(item);
                      });
                    },
                  );
                });
              },
        ),
        actions: [
          Tooltip(
            message: 'Change brightness mode', // Tooltip para accesibilidad[reference:1]
            child: IconButton(
              // El estado inicial ya está corregido en tu código, lo mantenemos.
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
      body: _tabs[i].widget,
      bottomNavigationBar: NavigationBar(
        selectedIndex: i,
        onDestinationSelected: (int index) {
          setState(() {
            i = index;
          });
        },
        destinations: [
          for (final tab in _tabs)
            NavigationDestination(icon: Icon(tab.icon), label: tab.label),
        ],
      ),
    );
  }
}
