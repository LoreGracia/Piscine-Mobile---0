import 'dart:js_interop';

import 'package:material_ui/material_ui.dart';

import 'currently.dart';
import 'today.dart';
import 'weekly.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: .fromSeed(
          seedColor: const Color(0xffbb86fc),
          brightness: Brightness.dark,
        ),
      ),
      home: const MyHomePage(title: 'weather_app'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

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
        title: const Text("Weather"),
        backgroundColor: Color.fromARGB(255, 65, 49, 78),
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
