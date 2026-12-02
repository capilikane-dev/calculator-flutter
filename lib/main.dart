import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101114),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF9F0A),
          surface: Color(0xFF1C1D22),
        ),
        useMaterial3: true,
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
  String _display = '0';
  String _history = '';
  double? _storedValue;
  String? _operator;
  bool _startNewNumber = false;

  void _press(String value) {
    setState(() {
      if (value == 'AC') {
        _clear();
      } else if (value == '⌫') {
        _backspace();
      } else if (value == '+/-') {
        _toggleSign();
      } else if (value == '%') {
        _applyPercent();
      } else if (_isOperator(value)) {
        _chooseOperator(value);
      } else if (value == '=') {
        _calculate();
      } else if (value == '.') {
        _inputDecimal();
      } else {
        _inputDigit(value);
      }
    });
  }

  bool _isOperator(String value) =>
      value == '+' || value == '−' || value == '×' || value == '÷';

  void _clear() {
    _display = '0';
    _history = '';
    _storedValue = null;
    _operator = null;
    _startNewNumber = false;
  }

  void _inputDigit(String digit) {
    if (_startNewNumber || _display == 'Error') {
      _display = digit;
      _startNewNumber = false;
    } else if (_display == '0') {
      _display = digit;
    } else if (_display.length < 14) {
      _display += digit;
    }
  }

  void _inputDecimal() {
    if (_startNewNumber || _display == 'Error') {
      _display = '0.';
      _startNewNumber = false;
    } else if (!_display.contains('.')) {
      _display += '.';
    }
  }

  void _backspace() {
    if (_display == 'Error' || _startNewNumber) {
      _display = '0';
      _startNewNumber = false;
    } else if (_display.length == 1 ||
        (_display.length == 2 && _display.startsWith('-'))) {
      _display = '0';
    } else {
      _display = _display.substring(0, _display.length - 1);
    }
  }

  void _toggleSign() {
    if (_display == '0' || _display == 'Error') return;
    _display = _display.startsWith('-') ? _display.substring(1) : '-$_display';
  }

  void _applyPercent() {
    final value = double.tryParse(_display);
    if (value == null) return;
    _display = _format(value / 100);
    _startNewNumber = true;
  }

  void _chooseOperator(String nextOperator) {
    final currentValue = double.tryParse(_display);
    if (currentValue == null) return;

    if (_operator != null && !_startNewNumber) {
      final result = _perform(_storedValue!, currentValue, _operator!);
      if (result == null) {
        _showError();
        return;
      }
      _display = _format(result);
    }

    _storedValue = double.parse(_display);
    _operator = nextOperator;
    _history = '$_display $nextOperator';
    _startNewNumber = true;
  }

  void _calculate() {
    final operator = _operator;
    final storedValue = _storedValue;
    final currentValue = double.tryParse(_display);
    if (operator == null || storedValue == null || currentValue == null) {
      return;
    }

    final result = _perform(storedValue, currentValue, operator);
    if (result == null) {
      _showError();
      return;
    }

    _history = '${_format(storedValue)} $operator $_display =';
    _display = _format(result);
    _storedValue = null;
    _operator = null;
    _startNewNumber = true;
  }

  double? _perform(double left, double right, String operator) {
    final result = switch (operator) {
      '+' => left + right,
      '−' => left - right,
      '×' => left * right,
      '÷' => right == 0 ? null : left / right,
      _ => null,
    };
    return result != null && result.isFinite ? result : null;
  }

  void _showError() {
    _display = 'Error';
    _history = '';
    _storedValue = null;
    _operator = null;
    _startNewNumber = true;
  }

  String _format(double value) {
    if (value == 0) return '0';
    if (value.abs() >= 1e14 || value.abs() < 1e-7) {
      return value.toStringAsPrecision(6);
    }
    return value.toStringAsPrecision(12).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'CALCULATOR',
                      style: TextStyle(
                        color: Color(0xFF8C8D93),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      _history,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF8C8D93),
                        fontSize: 22,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        _display,
                        key: const ValueKey('calculator-display'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 68,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  for (final row in const [
                    ['AC', '+/-', '%', '÷'],
                    ['7', '8', '9', '×'],
                    ['4', '5', '6', '−'],
                    ['1', '2', '3', '+'],
                    ['0', '.', '⌫', '='],
                  ])
                    Expanded(
                      child: Row(
                        children: [
                          for (final label in row)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(5),
                                child: _CalculatorButton(
                                  label: label,
                                  onPressed: () => _press(label),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CalculatorButton extends StatelessWidget {
  const _CalculatorButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isOperator = ['÷', '×', '−', '+', '='].contains(label);
    final isUtility = ['AC', '+/-', '%', '⌫'].contains(label);

    return Semantics(
      button: true,
      label: label == '⌫' ? 'Delete' : label,
      child: Material(
        color: isOperator
            ? const Color(0xFFFF9F0A)
            : isUtility
            ? const Color(0xFF33353B)
            : const Color(0xFF1C1D22),
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          key: ValueKey('key-$label'),
          onTap: onPressed,
          borderRadius: BorderRadius.circular(24),
          child: Center(
            child: label == '⌫'
                ? const Icon(Icons.backspace_outlined, size: 25)
                : Text(
                    label,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: label.length > 2 ? 21 : 27,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
