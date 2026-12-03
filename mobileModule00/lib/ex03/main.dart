import 'dart:js_interop';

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
  String history = "";
  String buffer = "";
  String n = "";
  String operator = "";
  bool error = false;
  final List<CalcStep> steps = [];
  int i = 0;

  void _onNumber(String value) {
    debugPrint(value);
    if (error) {
      history += buffer;
      buffer = "";
      error = false;
    }
    if (steps.isEmpty) {
      steps.add(CalcStep('', ''));
    }
    if (steps[i].operator.isNotEmpty) {
      steps.add(CalcStep('', ''));
      i++;
      debugPrint("NUEVO STEP");
    }
    if (value == '.') {
      debugPrint("pasa");
      if (steps[i].n.isEmpty || steps[i].n == '-') {
        setState(() {
          buffer += '0';
        });
        steps[i].n += '0';
      }
      if (steps[i].n.contains('.')) {
        return;
      }
    }
    setState(() {
      buffer += value;
    });
    steps[i].n += value;
    debugPrint("ADDED ${steps[i].n}");
    if (i != 0) {
      debugPrint("ADDED ${steps[i - 1].n}");
    }
  }

  void _onOperator(String value) {
    debugPrint(value);
    if (error) {
      history += buffer;
      buffer = "";
      error = false;
    }
    if (steps.isEmpty) {
      steps.add(CalcStep('', ''));
    }
    if (steps[i].n == '-') return;
    if (value == '-') {
      if (steps[i].n.isNotEmpty && steps[i].operator.isNotEmpty) {
        debugPrint("NEGATIVE NUMBER");
        steps.add(CalcStep('', ''));
        i++;
        debugPrint("NUEVO STEP");
        setState(() {
          buffer += value;
          steps[i].n += value;
        });
        return;
      } else if (steps[i].n.isEmpty) {
        debugPrint("NEGATIVE NUMBER A");
        setState(() {
          buffer += value;
          steps[i].n += value;
        });
        return;
      }
    }
    if (steps[i].n.isEmpty) {
      return;
    }
    setState(() {
      if (steps[i].operator.isNotEmpty) {
        buffer = buffer.substring(0, buffer.length - 1);
      }
      buffer += value;
    });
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
          temp.add(CalcStep(steps[i + 1].n, steps[i + 1].operator));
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
          String a = (double.tryParse(temp[i].n) ?? 0).toString();
          String b = (double.tryParse(temp[i + 1].n) ?? 0).toString();
          debugPrint("RESTA $a - $b");
          debugPrint((double.tryParse(temp[i + 1].n) ?? 0).toString());
          res -= double.tryParse(temp[i + 1].n) ?? 0;
          break;
      }
    }
    if (res.isInfinite || res.isNaN) error = true;
    debugPrint("ERROR $error");
    return res;
  }

  void _onEqual(String value) {
    debugPrint(value);
    if (steps.isEmpty) return;
    setState(() {
      buffer += value;
    });
    if (steps[i].n.isEmpty || steps[i].n == '-') {
      steps.removeLast();
      i--;
    }
    String res = _calculate().toString();
    debugPrint("RESULT $res");
    if (error) {
      setState(() {
        history = buffer;
        buffer = "Not allowed";
      });
    } else {
      setState(() {
        history = buffer;
        buffer = res;
      });
    }
    i = 0;
    steps.clear();
    steps.add(CalcStep('', ''));
    if (!error) steps[i].n = res;
  }

  void _onDelete(String value) {
    debugPrint(value);
    setState(() {
      history = "";
      buffer = "";
    });
    n = "";
    operator = "";
    steps.clear();
    i = 0;
  }

  void _onBack(String value) {
    debugPrint(value);
    if (error) {
      history += buffer;
      buffer = "";
      error = false;
    }
    if (steps.isEmpty || (i == 0 && steps[i].n.isEmpty)) return;
    if (steps[i].operator.isEmpty) {
      if (steps[i].n.isEmpty) {
        debugPrint("hola");
        i--;
        steps.removeLast();
      } else {
        steps[i].n = steps[i].n.substring(0, steps[i].n.length - 1);
        setState(() {
          buffer = buffer.substring(0, buffer.length - 1);
        });
        return;
      }
    }
    steps[i].operator = '';
    setState(() {
      buffer = buffer.substring(0, buffer.length - 1);
    });
    return;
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
                history.isEmpty ? '0' : history,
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
                buffer.isEmpty ? '0' : buffer,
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
