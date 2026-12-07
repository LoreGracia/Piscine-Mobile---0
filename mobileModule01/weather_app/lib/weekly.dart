import 'package:material_ui/material_ui.dart';

class Weekly extends StatelessWidget {
  const Weekly({super.key, required this.city});

  final String city;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: .center,
      children: [
        const Center(child: Text("Weekly")),
        Center(child: Text(city)),
      ],
    );
    ;
  }
}
