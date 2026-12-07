import 'package:material_ui/material_ui.dart';

class Today extends StatelessWidget {
  const Today({super.key, required this.city});

  final String city;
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
