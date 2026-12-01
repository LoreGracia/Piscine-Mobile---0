import 'package:material_ui/material_ui.dart';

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
      home: const MyHomePage(title: 'ex02'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class CalcStep {
  String n;
  String operator;

  CalcStep(this.n, this.operator);
}

class _MyHomePageState extends State<MyHomePage> {
  String expression = "";
  String result = "";
  String n = "";
  String operator = "";

  final List<CalcStep> steps = [];
  int i = 0;
  void _onDebug(String value) {
    debugPrint(value);
  }

  void _onNumber(String value) {
    debugPrint(value);
    result += value;
    steps[i].n += value;
  }

  double _calculate() {
    double res = double.parse(steps[0].n);
    for (var i = 1; i != steps.length; i--) {
      switch (steps[i].operator) {
        case '+':
          res += double.parse(steps[i].n);
          break;
        case '-':
          res -= double.parse(steps[i].n);
          break;
        case '÷':
          res /= double.parse(steps[i].n);
          break;
        case '×':
          res *= double.parse(steps[i].n);
          break;
      }
    }
    return res;
  }

  void _onEqual(String value) {
    debugPrint(value);
    if (steps[i].n.isEmpty) return;
    expression = result;
    result = _calculate().toString();
    i = 0;
  }

  void _onBack(String value) {
    debugPrint(value);
    if (i == 0 && steps[i].n.isEmpty) return;
  }

  @override
  Widget build(BuildContext context) {
    final List<String> numbers = [
      '1',
      '2',
      '3',
      '4',
      '5',
      '6',
      '7',
      '8',
      '9',
      '0',
      '.',
    ];
    final List<String> operators = ['+', '-', '÷', '×'];
    final List<String> actions = ['AC', 'C', '='];

    final bool isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    final double displayFontSize = isLandscape ? 22 : 40;
    final double displayPaddingV = isLandscape ? 2 : 12;
    final double displayPaddingH = isLandscape ? 12 : 16;
    final double gap = isLandscape ? 8 : 10;

    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text('Calculator')),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: displayPaddingH,
                vertical: displayPaddingV,
              ),
              alignment: Alignment.bottomRight,
              child: Text(
                expression.isEmpty ? '0' : expression,
                style: TextStyle(
                  fontSize: displayFontSize,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).highlightColor,
                ),
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: displayPaddingH,
                vertical: displayPaddingV,
              ),
              alignment: Alignment.bottomRight,
              child: Text(
                result.isEmpty ? '0' : result,
                style: TextStyle(
                  fontSize: displayFontSize,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(isLandscape ? 8 : 16),
                child: Column(
                  children: [
                    Expanded(
                      flex: 4, // proporcional a la cantidad de botones
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 3, // proporcional a la cantidad de botones
                            child: _buildGroupGrid(
                              buttons: numbers, // 11
                              columns: 3,
                              spacing: gap,
                              isLandscape: isLandscape,
                              color: Theme.of(context).primaryColorDark,
                            ),
                          ),
                          SizedBox(width: gap),

                          Expanded(
                            flex: 1,
                            child: _buildGroupGrid(
                              buttons: operators, // 4
                              columns: 1,
                              spacing: gap,
                              isLandscape: isLandscape,
                              color: Color.fromARGB(255, 37, 29, 40),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: gap),

                    Expanded(
                      flex: 1,
                      child: _buildGroupGrid(
                        buttons: actions, // 3
                        columns: 3, // 3 columnas para que quepan exactos
                        spacing: gap,
                        isLandscape: isLandscape,
                        color: Color.fromARGB(255, 57, 42, 68),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupGrid({
    required List<String> buttons,
    required int columns,
    required double spacing,
    required bool isLandscape,
    required Color color,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final int rows = (buttons.length / columns).ceil();
        final double totalSpacingH = spacing * (columns - 1);
        final double totalSpacingV = spacing * (rows - 1);

        final double cellWidth =
            (constraints.maxWidth - totalSpacingH) / columns;
        final double cellHeight =
            (constraints.maxHeight - totalSpacingV) / rows;

        final double aspectRatio = cellWidth / cellHeight;

        return GridView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: buttons.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            childAspectRatio: aspectRatio,
          ),
          itemBuilder: (context, index) {
            return ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: color),
              onPressed: () => _onDebug(buttons[index]),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  buttons[index],
                  style: TextStyle(fontSize: isLandscape ? 20 : 24),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
