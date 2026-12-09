import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      home: const CalculatorPage(),
    );
  }
}

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  // ---- State: everything the screen needs to remember ----
  String _display = '0'; // big number on screen
  String _expression = ''; // small text above, e.g. "12 +"
  double? _firstOperand; // number typed before the operator
  String? _operator; // + − × ÷
  bool _startNewNumber = false; // next digit replaces the display

  // Button layout: each inner list is one row.
  static const List<List<String>> _rows = [
    ['C', '⌫', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '−'],
    ['1', '2', '3', '+'],
    ['±', '0', '.', '='],
  ];

  static const Set<String> _operators = {'+', '−', '×', '÷'};

  // ---- Helpers ----
  double get _value {
    final text = _display.endsWith('.')
        ? _display.substring(0, _display.length - 1)
        : _display;
    return double.tryParse(text) ?? 0;
  }

  String _format(double v) {
    if (v == v.roundToDouble() && v.abs() < 1e12) {
      return v.toInt().toString();
    }
    var s = v.toStringAsPrecision(10);
    if (s.contains('e')) return s;
    if (s.contains('.')) {
      s = s.replaceFirst(RegExp(r'0+$'), '');
      s = s.replaceFirst(RegExp(r'\.$'), '');
    }
    return s;
  }

  double? _calculate(double a, double b, String op) {
    switch (op) {
      case '+':
        return a + b;
      case '−':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        return b == 0 ? null : a / b; // null = divide by zero
    }
    return null;
  }

  void _clearAll() {
    _display = '0';
    _expression = '';
    _firstOperand = null;
    _operator = null;
    _startNewNumber = false;
  }

  void _setError() {
    _clearAll();
    _display = 'Error';
    _startNewNumber = true;
  }

  // ---- Button handlers ----
  void _onButton(String label) {
    setState(() {
      // After an error, any button except C starts fresh.
      if (_display == 'Error') _clearAll();

      if (label == 'C') {
        _clearAll();
      } else if (label == '⌫') {
        _backspace();
      } else if (label == '±') {
        _toggleSign();
      } else if (label == '%') {
        _percent();
      } else if (label == '.') {
        _addDot();
      } else if (label == '=') {
        _equals();
      } else if (_operators.contains(label)) {
        _operatorPressed(label);
      } else {
        _addDigit(label);
      }
    });
  }

  void _addDigit(String d) {
    if (_startNewNumber || _display == '0') {
      _display = d;
      _startNewNumber = false;
    } else if (_display.replaceAll(RegExp(r'[-.]'), '').length < 12) {
      _display += d;
    }
  }

  void _addDot() {
    if (_startNewNumber) {
      _display = '0.';
      _startNewNumber = false;
    } else if (!_display.contains('.')) {
      _display += '.';
    }
  }

  void _backspace() {
    if (_startNewNumber) return;
    _display = _display.length > 1
        ? _display.substring(0, _display.length - 1)
        : '0';
    if (_display == '-') _display = '0';
  }

  void _toggleSign() {
    if (_display == '0') return;
    _display = _display.startsWith('-') ? _display.substring(1) : '-$_display';
  }

  void _percent() {
    _display = _format(_value / 100);
    _startNewNumber = true;
  }

  void _operatorPressed(String op) {
    if (_operator != null && !_startNewNumber) {
      // Chain: 2 + 3 + ... -> calculate 2 + 3 first.
      final result = _calculate(_firstOperand!, _value, _operator!);
      if (result == null) {
        _setError();
        return;
      }
      _firstOperand = result;
      _display = _format(result);
    } else if (_operator == null) {
      _firstOperand = _value;
    }
    _operator = op;
    _startNewNumber = true;
    _expression = '${_format(_firstOperand!)} $op';
  }

  void _equals() {
    if (_operator == null || _firstOperand == null) return;
    final second = _value;
    final result = _calculate(_firstOperand!, second, _operator!);
    if (result == null) {
      _setError();
      return;
    }
    _expression = '${_format(_firstOperand!)} $_operator ${_format(second)} =';
    _display = _format(result);
    _firstOperand = null;
    _operator = null;
    _startNewNumber = true;
  }

  // ---- UI ----
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(flex: 2, child: _buildDisplay(context)),
            Expanded(flex: 5, child: _buildKeypad(context)),
          ],
        ),
      ),
    );
  }

  Widget _buildDisplay(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      alignment: Alignment.bottomRight,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            _expression,
            style: TextStyle(fontSize: 24, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _display,
              style: const TextStyle(fontSize: 72, fontWeight: FontWeight.w300),
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeypad(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          for (final row in _rows)
            Expanded(
              child: Row(
                children: [
                  for (final label in row)
                    Expanded(child: _buildButton(context, label)),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildButton(BuildContext context, String label) {
    final scheme = Theme.of(context).colorScheme;

    Color background;
    Color foreground;
    if (label == '=') {
      background = scheme.primary;
      foreground = scheme.onPrimary;
    } else if (_operators.contains(label)) {
      background = scheme.primaryContainer;
      foreground = scheme.onPrimaryContainer;
    } else if (label == 'C' || label == '⌫' || label == '%' || label == '±') {
      background = scheme.secondaryContainer;
      foreground = scheme.onSecondaryContainer;
    } else {
      background = scheme.surfaceContainerHighest;
      foreground = scheme.onSurface;
    }

    return Padding(
      padding: const EdgeInsets.all(5),
      child: FilledButton(
        onPressed: () => _onButton(label),
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        child: Text(label, style: const TextStyle(fontSize: 28)),
      ),
    );
  }
}
