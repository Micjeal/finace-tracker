import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import '../../models/user_model.dart';
import '../../services/hive_service.dart';
import '../main_navigation.dart';

class MFAPage extends StatefulWidget {
  final User user;

  const MFAPage({super.key, required this.user});

  @override
  State<MFAPage> createState() => _MFAPageState();
}

class _MFAPageState extends State<MFAPage> {
  final LocalAuthentication _localAuth = LocalAuthentication();
  final _pinController = TextEditingController();
  bool _isLoading = false;
  bool _biometricAvailable = false;
  String? _storedPin;

  @override
  void initState() {
    super.initState();
    _checkBiometric();
    _storedPin = HiveService.getPin();
  }

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _checkBiometric() async {
    try {
      final isAvailable = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      final availableBiometrics = await _localAuth.getAvailableBiometrics();
      
      setState(() => _biometricAvailable = isAvailable && isDeviceSupported && availableBiometrics.isNotEmpty);
    } catch (e) {
      setState(() => _biometricAvailable = false);
    }
  }

  Future<void> _authenticateWithBiometric() async {
    if (!_biometricAvailable) {
      _showError('Biometric authentication not available');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final availableBiometrics = await _localAuth.getAvailableBiometrics();
      if (availableBiometrics.isEmpty) {
        _showError('No biometric methods available');
        return;
      }

      final isAuthenticated = await _localAuth.authenticate(
        localizedReason: 'Please authenticate to access your finance tracker',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
          useErrorDialogs: true,
        ),
      );

      if (isAuthenticated) {
        await HiveService.setBiometric(true);
        _navigateToHome();
      } else {
        _showError('Authentication cancelled');
      }
    } catch (e) {
      _showError('Biometric authentication failed: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _authenticateWithPin() async {
    final enteredPin = _pinController.text;
    
    if (_storedPin == null) {
      if (enteredPin.length >= 4) {
        await HiveService.setPin(enteredPin);
        _showSuccess('PIN set successfully');
        _navigateToHome();
      } else {
        _showError('PIN must be at least 4 digits');
      }
    } else {
      if (enteredPin == _storedPin) {
        _navigateToHome();
      } else {
        _showError('Incorrect PIN');
        _pinController.clear();
      }
    }
  }

  void _navigateToHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainNavigationPage()),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.security, size: 64, color: Color(0xFF1E3A8A)),
                      const SizedBox(height: 16),
                      Text('Welcome, ${widget.user.name}!', 
                           style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text('Choose your authentication method', 
                                 style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 32),
                      
                      if (_biometricAvailable) ...[
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isLoading ? null : _authenticateWithBiometric,
                            icon: const Icon(Icons.fingerprint),
                            label: const Text('Use Biometric'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: const Color(0xFF10B981),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Row(
                          children: [
                            Expanded(child: Divider()),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text('OR', style: TextStyle(color: Colors.grey)),
                            ),
                            Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                      
                      TextField(
                        controller: _pinController,
                        keyboardType: TextInputType.number,
                        obscureText: true,
                        maxLength: 6,
                        decoration: InputDecoration(
                          labelText: _storedPin == null ? 'Set PIN (4-6 digits)' : 'Enter PIN',
                          prefixIcon: const Icon(Icons.pin),
                          border: const OutlineInputBorder(),
                          counterText: '',
                        ),
                        onSubmitted: (_) => _authenticateWithPin(),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _authenticateWithPin,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            backgroundColor: const Color(0xFF1E3A8A),
                          ),
                          child: Text(_storedPin == null ? 'Set PIN' : 'Verify PIN',
                                     style: const TextStyle(color: Colors.white)),
                        ),
                      ),
                      
                      if (_isLoading) ...[
                        const SizedBox(height: 16),
                        const CircularProgressIndicator(),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}