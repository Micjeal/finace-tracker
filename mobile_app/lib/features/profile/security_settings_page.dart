import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import '../../services/hive_service.dart';
import '../../models/user_model.dart';

class SecuritySettingsPage extends StatefulWidget {
  const SecuritySettingsPage({super.key});

  @override
  State<SecuritySettingsPage> createState() => _SecuritySettingsPageState();
}

class _SecuritySettingsPageState extends State<SecuritySettingsPage> {
  final LocalAuthentication _localAuth = LocalAuthentication();
  User? _currentUser;
  bool _biometricEnabled = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    _currentUser = HiveService.getCurrentUser();
    if (_currentUser != null) {
      setState(() {
        _biometricEnabled = _currentUser!.pin != null;
      });
    }
  }

  Future<void> _changePIN() async {
    final newPin = await _showPinDialog('Enter New PIN');
    if (newPin != null) {
      final confirmPin = await _showPinDialog('Confirm New PIN');
      if (confirmPin == newPin && _currentUser != null) {
        final updatedUser = _currentUser!.copyWith(pin: newPin);
        await HiveService.saveUser(updatedUser);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PIN updated successfully')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PINs do not match'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<String?> _showPinDialog(String title) async {
    String pin = '';
    return showDialog<String>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (index) => Container(
                  margin: const EdgeInsets.all(4),
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: index < pin.length ? Colors.blue : Colors.grey[300],
                  ),
                )),
              ),
              const SizedBox(height: 20),
              GridView.builder(
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 1.5,
                ),
                itemCount: 12,
                itemBuilder: (context, index) {
                  if (index == 9) return const SizedBox();
                  if (index == 10) {
                    return TextButton(
                      onPressed: () => setState(() => pin += '0'),
                      child: const Text('0'),
                    );
                  }
                  if (index == 11) {
                    return IconButton(
                      onPressed: () => setState(() {
                        if (pin.isNotEmpty) pin = pin.substring(0, pin.length - 1);
                      }),
                      icon: const Icon(Icons.backspace),
                    );
                  }
                  return TextButton(
                    onPressed: () => setState(() {
                      if (pin.length < 4) pin += '${index + 1}';
                    }),
                    child: Text('${index + 1}'),
                  );
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: pin.length == 4 ? () => Navigator.pop(context, pin) : null,
              child: const Text('OK'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleBiometric(bool value) async {
    if (value) {
      final isAvailable = await _localAuth.canCheckBiometrics;
      if (isAvailable) {
        final isAuthenticated = await _localAuth.authenticate(
          localizedReason: 'Enable biometric authentication',
        );
        if (isAuthenticated && _currentUser != null) {
          final updatedUser = _currentUser!.copyWith(pin: '1234'); // Default PIN
          await HiveService.saveUser(updatedUser);
          setState(() => _biometricEnabled = true);
        }
      }
    } else {
      if (_currentUser != null) {
        final updatedUser = _currentUser!.copyWith(pin: null);
        await HiveService.saveUser(updatedUser);
        setState(() => _biometricEnabled = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Security Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.lock),
              title: const Text('Change PIN'),
              subtitle: const Text('Update your security PIN'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: _changePIN,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.fingerprint),
              title: const Text('Biometric Authentication'),
              subtitle: const Text('Use fingerprint or face unlock'),
              value: _biometricEnabled,
              onChanged: _toggleBiometric,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.history),
              title: const Text('Login History'),
              subtitle: const Text('View recent login attempts'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {},
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              subtitle: const Text('Sign out of your account'),
              onTap: () async {
                if (_currentUser != null) {
                  final updatedUser = _currentUser!.copyWith(isLoggedIn: false);
                  await HiveService.saveUser(updatedUser);
                  Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}