import 'package:flutter/material.dart';
import 'dart:math' as math;

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  String _display = '0';
  String _previousNumber = '';
  String _operation = '';
  bool _waitingForOperand = false;
  bool _isScientific = false;

  void _inputNumber(String number) {
    setState(() {
      if (_waitingForOperand) {
        _display = number;
        _waitingForOperand = false;
      } else {
        _display = _display == '0' ? number : _display + number;
      }
    });
  }

  void _inputOperation(String nextOperation) {
    setState(() {
      if (_previousNumber.isEmpty) {
        _previousNumber = _display;
      } else if (!_waitingForOperand) {
        _calculate();
      }

      _waitingForOperand = true;
      _operation = nextOperation;
    });
  }

  void _scientificOperation(String operation) {
    double current = double.tryParse(_display) ?? 0;
    double result = 0;

    switch (operation) {
      case 'sin':
        result = math.sin(current * math.pi / 180);
        break;
      case 'cos':
        result = math.cos(current * math.pi / 180);
        break;
      case 'tan':
        result = math.tan(current * math.pi / 180);
        break;
      case 'ln':
        result = math.log(current);
        break;
      case 'log':
        result = math.log(current) / math.log(10);
        break;
      case 'sqrt':
        result = math.sqrt(current);
        break;
      case 'x²':
        result = current * current;
        break;
      case '1/x':
        result = current != 0 ? 1 / current : 0;
        break;
      case 'π':
        result = math.pi;
        break;
      case 'e':
        result = math.e;
        break;
    }

    setState(() {
      _display = _formatResult(result);
      _waitingForOperand = true;
    });
  }

  void _calculate() {
    double prev = double.tryParse(_previousNumber) ?? 0;
    double current = double.tryParse(_display) ?? 0;
    double result = 0;

    switch (_operation) {
      case '+':
        result = prev + current;
        break;
      case '-':
        result = prev - current;
        break;
      case '×':
        result = prev * current;
        break;
      case '÷':
        result = current != 0 ? prev / current : 0;
        break;
      case '^':
        result = math.pow(prev, current).toDouble();
        break;
      default:
        return;
    }

    setState(() {
      _display = _formatResult(result);
      _previousNumber = '';
      _operation = '';
      _waitingForOperand = true;
    });
  }

  String _formatResult(double result) {
    if (result == result.toInt()) {
      return result.toInt().toString();
    } else {
      return result.toStringAsFixed(8).replaceAll(RegExp(r'0*$'), '').replaceAll(RegExp(r'\.$'), '');
    }
  }

  void _clear() {
    setState(() {
      _display = '0';
      _previousNumber = '';
      _operation = '';
      _waitingForOperand = false;
    });
  }

  void _inputDecimal() {
    setState(() {
      if (_waitingForOperand) {
        _display = '0.';
        _waitingForOperand = false;
      } else if (!_display.contains('.')) {
        _display = _display + '.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scientific Calculator'),
        backgroundColor: Colors.blueGrey[900],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_isScientific ? Icons.calculate : Icons.functions),
            onPressed: () => setState(() => _isScientific = !_isScientific),
          ),
        ],
      ),
      backgroundColor: Colors.grey[900],
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.grey[900]!, Colors.grey[800]!],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (_previousNumber.isNotEmpty && _operation.isNotEmpty)
                    Text(
                      '$_previousNumber $_operation',
                      style: const TextStyle(color: Colors.grey, fontSize: 20),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    _display,
                    style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.w300),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          if (_isScientific) _buildScientificPanel(),
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  _buildButtonRow([
                    _buildButton('C', Colors.red[700]!, Colors.white, _clear),
                    _buildButton('÷', Colors.orange, Colors.white, () => _inputOperation('÷')),
                    _buildButton('×', Colors.orange, Colors.white, () => _inputOperation('×')),
                    _buildButton('-', Colors.orange, Colors.white, () => _inputOperation('-')),
                  ]),
                  _buildButtonRow([
                    _buildButton('7', Colors.grey[700]!, Colors.white, () => _inputNumber('7')),
                    _buildButton('8', Colors.grey[700]!, Colors.white, () => _inputNumber('8')),
                    _buildButton('9', Colors.grey[700]!, Colors.white, () => _inputNumber('9')),
                    _buildButton('+', Colors.orange, Colors.white, () => _inputOperation('+')),
                  ]),
                  _buildButtonRow([
                    _buildButton('4', Colors.grey[700]!, Colors.white, () => _inputNumber('4')),
                    _buildButton('5', Colors.grey[700]!, Colors.white, () => _inputNumber('5')),
                    _buildButton('6', Colors.grey[700]!, Colors.white, () => _inputNumber('6')),
                    _buildButton('^', Colors.blue[700]!, Colors.white, () => _inputOperation('^')),
                  ]),
                  _buildButtonRow([
                    _buildButton('1', Colors.grey[700]!, Colors.white, () => _inputNumber('1')),
                    _buildButton('2', Colors.grey[700]!, Colors.white, () => _inputNumber('2')),
                    _buildButton('3', Colors.grey[700]!, Colors.white, () => _inputNumber('3')),
                    _buildButton('=', Colors.green[700]!, Colors.white, _calculate),
                  ]),
                  _buildButtonRow([
                    _buildButton('0', Colors.grey[700]!, Colors.white, () => _inputNumber('0'), flex: 2),
                    _buildButton('.', Colors.grey[700]!, Colors.white, _inputDecimal),
                    _buildButton('⌫', Colors.grey[600]!, Colors.white, () {
                      if (_display.length > 1) {
                        setState(() => _display = _display.substring(0, _display.length - 1));
                      } else {
                        setState(() => _display = '0');
                      }
                    }),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScientificPanel() {
    return Container(
      height: 120,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[800],
        border: Border(bottom: BorderSide(color: Colors.grey[600]!)),
      ),
      child: Column(
        children: [
          _buildButtonRow([
            _buildScientificButton('sin', () => _scientificOperation('sin')),
            _buildScientificButton('cos', () => _scientificOperation('cos')),
            _buildScientificButton('tan', () => _scientificOperation('tan')),
            _buildScientificButton('ln', () => _scientificOperation('ln')),
          ]),
          _buildButtonRow([
            _buildScientificButton('log', () => _scientificOperation('log')),
            _buildScientificButton('√', () => _scientificOperation('sqrt')),
            _buildScientificButton('x²', () => _scientificOperation('x²')),
            _buildScientificButton('1/x', () => _scientificOperation('1/x')),
          ]),
          _buildButtonRow([
            _buildScientificButton('π', () => _scientificOperation('π')),
            _buildScientificButton('e', () => _scientificOperation('e')),
            _buildScientificButton('(', () {}),
            _buildScientificButton(')', () {}),
          ]),
        ],
      ),
    );
  }

  Widget _buildButtonRow(List<Widget> buttons) {
    return Expanded(
      child: Row(children: buttons),
    );
  }

  Widget _buildButton(String text, Color backgroundColor, Color textColor, VoidCallback onPressed, {int flex = 1}) {
    return Expanded(
      flex: flex,
      child: Container(
        margin: const EdgeInsets.all(2),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor,
            foregroundColor: textColor,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.all(16),
            elevation: 3,
          ),
          child: Text(text, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500)),
        ),
      ),
    );
  }

  Widget _buildScientificButton(String text, VoidCallback onPressed) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(2),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[600],
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.all(8),
          ),
          child: Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
        ),
      ),
    );
  }
}