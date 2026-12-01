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
  bool restart = false;
  void _onDebug(String value) {
    debugPrint(value);
  }

  void _onNumber(String value) {
    debugPrint(value);
    if (restart) {
      expression += result;
      result = "";
      restart = false;
    }
    if (value == '.' && (steps[i].n.isEmpty || steps[i].n.endsWith('.'))) {
      return;
    }
    if (steps.isEmpty) {
      steps.add(CalcStep('', ''));
    }
    if (steps[i].operator.isNotEmpty) {
      steps.add(CalcStep('', ''));
      i++;
    }
    result += value;
    steps[i].n += value;
  }

  void _onOperator(String value) {
    debugPrint(value);
    if (steps[i].n.isEmpty) return;
    result += value;
    steps[i].operator = value;
  }

  double _calculate() {
    // if (steps[i].operator.isNotEmpty) steps[i].operator = "";
    final List<CalcStep> temp = [];
    temp.add(CalcStep(steps[0].n, steps[0].operator));
    for (var i = 0, j = 0; i != steps.length - 1; i++) {
      switch (steps[i].operator) {
        case '÷':
          double tmp =
              (double.tryParse(temp[i + j].n) ?? 0) /
              (double.tryParse(steps[i + 1].n) ?? 0);
          temp[i + j].n = tmp.toString();
          temp[i + j].operator = steps[i + 1].operator;
          j--;
          break;
        case '×':
          double tmp =
              (double.tryParse(temp[i + j].n) ?? 0) *
              (double.tryParse(steps[i + 1].n) ?? 0);
          temp[i + j].n = tmp.toString();
          temp[i + j].operator = steps[i + 1].operator;
          j--;
          break;
        default:
          temp.add(CalcStep(steps[i].n, steps[i].operator));
          break;
      }
    }
    double res = double.tryParse(temp[0].n) ?? 0;
    for (var i = 0; i != temp.length - 1; i++) {
      switch (temp[i].operator) {
        case '+':
          res += double.tryParse(temp[i + 1].n) ?? 0;
          break;
        case '-':
          res -= double.tryParse(temp[i + 1].n) ?? 0;
          break;
      }
    }
    return res;
  }

  void _onEqual(String value) {
    debugPrint(value);
    result += value;
    if (steps.isEmpty || steps[i].n.isEmpty) return;
    expression = result;
    result = _calculate().toString();
    i = 0;
    steps.clear();
    steps[i].n = result;
    restart = true;
  }

  void _onDelete(String value) {
    debugPrint(value);
    expression = "";
    result = "";
    n = "";
    operator = "";
    steps.clear;
    i = 0;
    restart = false;
  }

  void _onBack(String value) {
    debugPrint(value);
    if (steps.isEmpty && steps[i].n.isEmpty) return;
    if (steps[i].operator.isEmpty) {
      if (steps[i].n.isEmpty) {
        i--;
        steps.removeLast();
        return;
      } else {
        steps[i].n = steps[i].n.substring(0, steps[i].n.length - 1);
        return;
      }
    } else {
      steps[i].operator = "";
      return;
    }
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
    final Map<String, void Function(String)> actions = {
      'AC': _onDelete,
      'C': _onBack,
      '=': _onEqual,
    };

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
                      flex: 4,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 3,
                            child: _buildGroupGrid(
                              buttons: numbers,
                              columns: 3,
                              spacing: gap,
                              isLandscape: isLandscape,
                              color: Theme.of(context).primaryColorDark,
                              onPressed: _onNumber,
                            ),
                          ),
                          SizedBox(width: gap),

                          Expanded(
                            flex: 1,
                            child: _buildGroupGrid(
                              buttons: operators,
                              columns: 1,
                              spacing: gap,
                              isLandscape: isLandscape,
                              color: Color.fromARGB(255, 37, 29, 40),
                              onPressed: _onOperator,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: gap),

                    Expanded(
                      flex: 1,
                      child: _buildGroupGrid(
                        buttons: actions.keys.toList(),
                        columns: 3,
                        spacing: gap,
                        isLandscape: isLandscape,
                        color: Color.fromARGB(255, 57, 42, 68),
                        onPressed: (label) => actions[label]?.call(label),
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
    required void Function(String) onPressed,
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
              onPressed: () => onPressed(buttons[index]),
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
