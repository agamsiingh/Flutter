import 'package:flutter/material.dart';

void main() {
  runApp(CalculatorApp());
}

class CalculatorApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'iOS Style Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  @override
  _CalculatorScreenState createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _input = '';
  String _output = '0';
  String _operator = '';
  double? _num1;
  double? _num2;

  void _buttonPressed(String value) {
    setState(() {
      if (value == 'AC') {
        _input = '';
        _output = '0';
        _operator = '';
        _num1 = null;
        _num2 = null;
      } else if (value == '+' || value == '-' || value == '×' || value == '÷') {
        if (_input.isNotEmpty) {
          _num1 = double.tryParse(_input);
          _operator = value;
          _input = '';
        }
      } else if (value == '=') {
        if (_input.isNotEmpty && _operator.isNotEmpty) {
          _num2 = double.tryParse(_input);
          if (_num1 != null && _num2 != null) {
            double result = 0;
            switch (_operator) {
              case '+':
                result = _num1! + _num2!;
                break;
              case '-':
                result = _num1! - _num2!;
                break;
              case '×':
                result = _num1! * _num2!;
                break;
              case '÷':
                result = _num2 != 0 ? _num1! / _num2! : 0;
                break;
            }
            _output = result.toString();
            _input = '';
            _operator = '';
            _num1 = null;
            _num2 = null;
          }
        }
      } else if (value == '+/-') {
        if (_input.isNotEmpty) {
          if (_input.startsWith('-')) {
            _input = _input.substring(1);
          } else {
            _input = '-$_input';
          }
        }
      } else if (value == '%') {
        if (_input.isNotEmpty) {
          double number = double.tryParse(_input) ?? 0;
          _input = (number / 100).toString();
        }
      } else {
        _input += value;
      }

      if (_input.isNotEmpty) {
        _output = _input;
      }
    });
  }

  Widget _buildButton(String label, {Color? textColor, Color? fillColor}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: MaterialButton(
        onPressed: () => _buttonPressed(label),
        shape: CircleBorder(),
        color: fillColor ?? Colors.grey[850],
        padding: EdgeInsets.all(20),
        child: Text(
          label,
          style: TextStyle(fontSize: 26, color: textColor ?? Colors.white),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final buttonLayout = [
      ['AC', '+/-', '%', '÷'],
      ['7', '8', '9', '×'],
      ['4', '5', '6', '-'],
      ['1', '2', '3', '+'],
      ['0', '.', '=',],
    ];

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                alignment: Alignment.bottomRight,
                padding: EdgeInsets.all(20),
                child: Text(
                  _output,
                  style: TextStyle(fontSize: 50, color: Colors.white),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            ...buttonLayout.map((row) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: row.map((label) {
                  final isOperator = ['÷', '×', '-', '+', '='].contains(label);
                  final isSpecial = ['AC', '+/-', '%'].contains(label);
                  final isZero = label == '0';

                  return Expanded(
                    flex: isZero ? 2 : 1,
                    child: _buildButton(
                      label,
                      textColor: isOperator ? Colors.black : Colors.white,
                      fillColor: isOperator
                          ? Colors.orange
                          : isSpecial
                              ? Colors.grey
                              : Colors.grey[850],
                    ),
                  );
                }).toList(),
              );
            }),
          ],
        ),
      ),
    );
  }
}
