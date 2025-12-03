import 'package:flutter/material.dart';
import '../../services/settings_service.dart';
import '../../services/export_service.dart';
import '../../services/biometric_service.dart';
import '../../services/cache_service.dart';
import '../../services/theme_service.dart';
import '../../services/currency_service.dart';
import '../../widgets/pin_setup_dialog.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notifications = true;
  bool _darkMode = false;
  bool _offlineSync = true;
  bool _biometric = false;
  String _currency = 'USD';
  String _locale = 'en_US';
  bool _hasPin = false;
  bool _biometricAvailable = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final currency = await SettingsService.getCurrency();
    final locale = await SettingsService.getLocale();
    final notifications = await SettingsService.getNotifications();
    final darkMode = await SettingsService.getDarkMode();
    final offlineSync = await SettingsService.getOfflineSync();
    final biometric = await SettingsService.getBiometric();
    final pin = await SettingsService.getPin();
    final biometricAvailable = await BiometricService.isAvailable();

    setState(() {
      _currency = currency;
      _locale = locale;
      _notifications = notifications;
      _darkMode = darkMode;
      _offlineSync = offlineSync;
      _biometric = biometric;
      _hasPin = pin != null;
      _biometricAvailable = biometricAvailable;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          _buildSection('Currency & Formatting', [
            ListTile(
              leading: const Icon(Icons.currency_exchange),
              title: const Text('Default Currency'),
              subtitle: Text(_currency),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showCurrencyPicker(),
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: const Text('Locale'),
              subtitle: Text(_locale),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showLocalePicker(),
            ),
          ]),
          _buildSection('Security', [
            ListTile(
              leading: const Icon(Icons.fingerprint),
              title: const Text('Biometric Authentication'),
              trailing: Switch(
                value: _biometric,
                onChanged: _biometricAvailable ? _toggleBiometric : null,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.lock),
              title: const Text('PIN Lock'),
              subtitle: Text(_hasPin ? 'PIN is set' : 'No PIN set'),
              trailing: _hasPin 
                ? PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'change') {
                        _setupPin();
                      } else if (value == 'remove') {
                        _removePin();
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'change',
                        child: Text('Change PIN'),
                      ),
                      const PopupMenuItem(
                        value: 'remove',
                        child: Text('Remove PIN'),
                      ),
                    ],
                  )
                : const Icon(Icons.chevron_right),
              onTap: _hasPin ? null : _setupPin,
            ),
          ]),
          _buildSection('Data Export', [
            ListTile(
              leading: const Icon(Icons.file_download),
              title: const Text('Export to CSV'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _exportData('CSV'),
            ),
            ListTile(
              leading: const Icon(Icons.account_balance),
              title: const Text('Export to OFX'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _exportData('OFX'),
            ),
          ]),
          _buildSection('Sync & Storage', [
            ListTile(
              leading: const Icon(Icons.cloud_off),
              title: const Text('Offline Sync'),
              subtitle: const Text('Keep data synced when offline'),
              trailing: Switch(
                value: _offlineSync,
                onChanged: _toggleOfflineSync,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.storage),
              title: const Text('Clear Cache'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _clearCache(),
            ),
          ]),
          _buildSection('Preferences', [
            ListTile(
              leading: const Icon(Icons.notifications),
              title: const Text('Notifications'),
              trailing: Switch(
                value: _notifications,
                onChanged: _toggleNotifications,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dark_mode),
              title: const Text('Dark Mode'),
              trailing: Switch(
                value: _darkMode,
                onChanged: _toggleDarkMode,
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ...children,
        const Divider(),
      ],
    );
  }

  void _showCurrencyPicker() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Currency'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: CurrencyService.getSupportedCurrencies()
              .map((currency) => ListTile(
                    title: Text(currency),
                    onTap: () async {
                      await SettingsService.setCurrency(currency);
                      setState(() => _currency = currency);
                      Navigator.pop(context);
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _showLocalePicker() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Locale'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['en_US', 'en_GB', 'de_DE', 'fr_FR', 'es_ES', 'ja_JP']
              .map((locale) => ListTile(
                    title: Text(locale),
                    onTap: () async {
                      await SettingsService.setLocale(locale);
                      setState(() => _locale = locale);
                      Navigator.pop(context);
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  Future<void> _exportData(String format) async {
    try {
      if (format == 'CSV') {
        await ExportService.exportToCSV();
      } else if (format == 'OFX') {
        await ExportService.exportToOFX();
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Data exported to $format successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    }
  }

  Future<void> _toggleNotifications(bool value) async {
    await SettingsService.setNotifications(value);
    setState(() => _notifications = value);
  }

  Future<void> _toggleDarkMode(bool value) async {
    await SettingsService.setDarkMode(value);
    setState(() => _darkMode = value);
    ThemeService().toggleTheme();
  }

  Future<void> _toggleOfflineSync(bool value) async {
    await SettingsService.setOfflineSync(value);
    setState(() => _offlineSync = value);
  }

  Future<void> _toggleBiometric(bool value) async {
    if (value) {
      final authenticated = await BiometricService.authenticate();
      if (authenticated) {
        await SettingsService.setBiometric(true);
        setState(() => _biometric = true);
      }
    } else {
      await SettingsService.setBiometric(false);
      setState(() => _biometric = false);
    }
  }

  Future<void> _setupPin() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => const PinSetupDialog(),
    );
    if (result == true) {
      setState(() => _hasPin = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN set successfully')),
      );
    }
  }

  Future<void> _removePin() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove PIN'),
        content: const Text('Are you sure you want to remove your PIN?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      await SettingsService.setPin(null);
      setState(() => _hasPin = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN removed successfully')),
      );
    }
  }

  void _clearCache() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Cache'),
        content: const Text('This will clear all cached data. Continue?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await CacheService.clearCache();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cache cleared successfully')),
              );
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}