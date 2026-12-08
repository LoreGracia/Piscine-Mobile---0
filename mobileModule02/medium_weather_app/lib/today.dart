import 'package:material_ui/material_ui.dart';

class Today extends StatelessWidget {
  const Today({super.key, required this.city, required this.data});

  final String city;
  final dynamic data;
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: .center,
      children: [
        const Center(child: Text("Today")),
        Center(child: Text(city)),
      ],
    );
  }
}
