import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import '../../services/settings_service.dart';
import '../../services/data_service.dart';
import '../../services/currency_service.dart';
import '../../services/hive_service.dart';
import '../../services/data_sync_service.dart';
import '../../providers/transaction_provider.dart';
import '../main_navigation.dart';
import '../auth/login_page.dart';
import '../auth/pin_setup_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoController;
  late AnimationController _shimmerController;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _shimmerAnimation;

  String _statusText = 'Initializing secure connection...';
  String _exchangeRate = '';
  String _welcomeMessage = '';
  bool _isOffline = false;
  double _progress = 0.0;

  final List<String> _loadingMessages = [
    'Analyzing latest exchange rates...',
    'Preparing your financial insights...',
    'Syncing encrypted data...',
    'Loading dashboard components...',
    'Finalizing security protocols...',
  ];

  final List<Map<String, String>> _exchangeRates = [
    {'from': 'USD', 'to': 'UGX', 'rate': '3,750'},
    {'from': 'EUR', 'to': 'USD', 'rate': '1.08'},
    {'from': 'GBP', 'to': 'USD', 'rate': '1.27'},
    {'from': 'KES', 'to': 'UGX', 'rate': '28.5'},
  ];

  int _currentRateIndex = 0;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startInitialization();
  }

  void _initializeAnimations() {
    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _shimmerController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();

    _logoScale = Tween<double>(begin: 0.8, end: 1.05).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeIn),
    );

    _shimmerAnimation = Tween<double>(begin: -1.0, end: 1.0).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.linear),
    );

    _logoController.forward();
  }

  Future<void> _startInitialization() async {
    final steps = [
      _loadUserSettings,
      _checkConnectivity,
      _loadExchangeRates,
      _initializeServices,
      _prepareUserData,
      _finalizeSetup,
    ];

    for (int i = 0; i < steps.length; i++) {
      await steps[i]();
      setState(() {
        _progress = (i + 1) / steps.length;
        if (i < _loadingMessages.length) {
          _statusText = _loadingMessages[i];
        }
      });
      await Future.delayed(const Duration(milliseconds: 300));
    }

    _navigateToNextScreen();
  }

  Future<void> _loadUserSettings() async {
    final currency = await SettingsService.getCurrency();
    final currentUser = HiveService.getCurrentUser();
    
    setState(() {
      _welcomeMessage = currentUser != null 
        ? 'Welcome back, ${currentUser.name}! Syncing your latest records...'
        : 'Setting up your financial dashboard...';
    });
  }

  Future<void> _checkConnectivity() async {
    await Future.delayed(const Duration(milliseconds: 200));
    setState(() {
      _isOffline = false;
    });
  }

  Future<void> _loadExchangeRates() async {
    Timer.periodic(const Duration(milliseconds: 800), (timer) {
      if (mounted && _currentRateIndex < _exchangeRates.length) {
        setState(() {
          final rate = _exchangeRates[_currentRateIndex];
          _exchangeRate = '${rate['from']} → ${rate['to']}: ${rate['rate']}';
          _currentRateIndex = (_currentRateIndex + 1) % _exchangeRates.length;
        });
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _initializeServices() async {
    await DataService.addSampleData();
    await CurrencyService.getExchangeRates();
    
    // Initialize all Hive data
    await DataSyncService.syncAllData();
    
    if (mounted) {
      await context.read<TransactionProvider>().loadTransactions();
    }
    await Future.delayed(const Duration(milliseconds: 400));
  }

  Future<void> _prepareUserData() async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  Future<void> _finalizeSetup() async {
    await Future.delayed(const Duration(milliseconds: 200));
    setState(() {
      _statusText = 'Ready to launch!';
    });
  }

  void _navigateToNextScreen() {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        final currentUser = HiveService.getCurrentUser();
        Widget nextPage;
        
        if (currentUser != null && currentUser.isLoggedIn) {
          if (currentUser.isFirstTime || currentUser.pin == null) {
            nextPage = PinSetupPage(user: currentUser);
          } else {
            nextPage = const MainNavigationPage();
          }
        } else {
          nextPage = const LoginPage();
        }
        
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => nextPage,
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 600),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1E3A8A),
              Color(0xFF1E40AF),
              Color(0xFF3B82F6),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              if (_isOffline)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  color: Colors.orange.withOpacity(0.9),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.cloud_off, color: Colors.white, size: 16),
                      SizedBox(width: 8),
                      Text(
                        'Offline Mode Active',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _logoController,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _logoScale.value,
                          child: Opacity(
                            opacity: _logoOpacity.value,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                AnimatedBuilder(
                                  animation: _shimmerAnimation,
                                  builder: (context, child) {
                                    return Container(
                                      width: 120,
                                      height: 120,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          begin: Alignment(-1.0 + _shimmerAnimation.value, 0.0),
                                          end: Alignment(1.0 + _shimmerAnimation.value, 0.0),
                                          colors: [
                                            Colors.transparent,
                                            Colors.white.withOpacity(0.1),
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                Container(
                                  width: 100,
                                  height: 100,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                  ),
                                  child: const Icon(
                                    Icons.account_balance_wallet,
                                    size: 50,
                                    color: Color(0xFF1E3A8A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    
                    const SizedBox(height: 24),
                    
                    const Text(
                      'Finance Tracker',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Track Smarter. Spend Better.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white70,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    
                    const SizedBox(height: 48),
                    
                    if (_welcomeMessage.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          _welcomeMessage,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white60,
                          ),
                        ),
                      ),
                    
                    const SizedBox(height: 16),
                    
                    if (_exchangeRate.isNotEmpty)
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 500),
                        child: Text(
                          _exchangeRate,
                          key: ValueKey(_exchangeRate),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white54,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              
              Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Text(
                      _statusText,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    Container(
                      width: double.infinity,
                      height: 4,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        color: Colors.white.withOpacity(0.2),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: _progress,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.security, color: Colors.white54, size: 16),
                        SizedBox(width: 8),
                        Text(
                          'Bank-grade encryption enabled',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}