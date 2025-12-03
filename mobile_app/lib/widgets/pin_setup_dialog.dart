import 'package:flutter/material.dart';
import '../services/settings_service.dart';

class PinSetupDialog extends StatefulWidget {
  const PinSetupDialog({super.key});

  @override
  State<PinSetupDialog> createState() => _PinSetupDialogState();
}

class _PinSetupDialogState extends State<PinSetupDialog> {
  String _pin = '';
  String _confirmPin = '';
  bool _isConfirming = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isConfirming ? 'Confirm PIN' : 'Set PIN'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_isConfirming ? 'Re-enter your PIN' : 'Enter a 4-digit PIN'),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(4, (index) {
              final currentPin = _isConfirming ? _confirmPin : _pin;
              return Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: index < currentPin.length 
                    ? Theme.of(context).primaryColor 
                    : Colors.grey[300],
                ),
              );
            }),
          ),
          const SizedBox(height: 24),
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 3,
            childAspectRatio: 1.5,
            children: [
              ...List.generate(9, (index) => _buildNumberButton('${index + 1}')),
              const SizedBox(),
              _buildNumberButton('0'),
              _buildActionButton(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNumberButton(String number) {
    return TextButton(
      onPressed: () => _onNumberPressed(number),
      child: Text(number, style: const TextStyle(fontSize: 24)),
    );
  }

  Widget _buildActionButton() {
    return TextButton(
      onPressed: _onBackPressed,
      child: const Icon(Icons.backspace),
    );
  }

  void _onNumberPressed(String number) {
    if (_isConfirming) {
      if (_confirmPin.length < 4) {
        setState(() => _confirmPin += number);
        if (_confirmPin.length == 4) {
          _validatePin();
        }
      }
    } else {
      if (_pin.length < 4) {
        setState(() => _pin += number);
        if (_pin.length == 4) {
          setState(() => _isConfirming = true);
        }
      }
    }
  }

  void _onBackPressed() {
    if (_isConfirming) {
      if (_confirmPin.isNotEmpty) {
        setState(() => _confirmPin = _confirmPin.substring(0, _confirmPin.length - 1));
      }
    } else {
      if (_pin.isNotEmpty) {
        setState(() => _pin = _pin.substring(0, _pin.length - 1));
      }
    }
  }

  void _validatePin() {
    if (_pin == _confirmPin) {
      SettingsService.setPin(_pin);
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _confirmPin = '';
        _isConfirming = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PINs do not match. Try again.')),
      );
    }
  }
}