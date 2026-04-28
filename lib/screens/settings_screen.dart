import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import '../utils/translations.dart';
import '../services/haptic_service.dart';
import '../services/preset_service.dart';
import '../services/theme_provider.dart';
import '../services/bluetooth_service.dart';
import '../services/state_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _selectedLanguage = Translations.currentLanguage;
  String _appVersion = '';
  String _buildNumber = '';
  String _platform = '';
  bool _hapticEnabled = true;
  bool _heartbeatLedEnabled = false;
  bool _heartbeatPulsatorsEnabled = false;
  bool _powerModeAllowCharging = false;

  @override
  void initState() {
    super.initState();
    _loadAppInfo();
    _loadHapticSettings();
    _loadHeartbeatSettings();
    _loadPowerModeSettings();
  }

  Future<void> _loadAppInfo() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        _appVersion = packageInfo.version;
        _buildNumber = packageInfo.buildNumber;
        _platform = Platform.isAndroid ? 'Android' : Platform.isIOS ? 'iOS' : 'Unknown';
      });
    } catch (e) {
      setState(() {
        _appVersion = 'Unknown';
        _buildNumber = 'Unknown';
        _platform = 'Unknown';
      });
    }
  }

  Future<void> _loadHapticSettings() async {
    setState(() {
      _hapticEnabled = HapticService.isEnabled;
    });
  }
  
  Future<void> _loadHeartbeatSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _heartbeatLedEnabled = prefs.getBool('heartbeat_led_enabled') ?? false;
        _heartbeatPulsatorsEnabled = prefs.getBool('heartbeat_pulsators_enabled') ?? false;
      });
    } catch (e) {
      print('Error loading heartbeat settings: $e');
      setState(() {
        _heartbeatLedEnabled = false;
        _heartbeatPulsatorsEnabled = false;
      });
    }
  }
  
  Future<void> _saveHeartbeatSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('heartbeat_led_enabled', _heartbeatLedEnabled);
      await prefs.setBool('heartbeat_pulsators_enabled', _heartbeatPulsatorsEnabled);
    } catch (e) {
      print('Error saving heartbeat settings: $e');
    }
  }
  
  Future<void> _loadPowerModeSettings() async {
    try {
      final powerMode = await StateService().getPowerMode();
      setState(() {
        _powerModeAllowCharging = powerMode;
      });
    } catch (e) {
      print('Error loading power mode settings: $e');
      setState(() {
        _powerModeAllowCharging = false;
      });
    }
  }
  
  Future<void> _savePowerModeSettings() async {
    try {
      await StateService().setPowerMode(_powerModeAllowCharging);
      await BluetoothManager().setPowerMode(_powerModeAllowCharging);
    } catch (e) {
      print('Error saving power mode settings: $e');
    }
  }
  
  void _showPowerModeOverlay(bool enabled) {
    final message = enabled 
      ? 'PWR=1 - Pozwala pracować podczas ładowania'
      : 'PWR=0 - Blokuje pracę gdy USB podłączone';
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        backgroundColor: enabled ? Colors.green : Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        title: Text(
          Translations.tr('settings'),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        iconTheme: IconThemeData(color: Theme.of(context).iconTheme.color),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sekcja języka
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Translations.tr('language_section_title'),
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Przyciski języków w stylu presetów
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildLanguageButton('pl', '🇵🇱', 'Polski'),
                      _buildLanguageButton('en', '🇬🇧', 'English'),
                      _buildLanguageButton('de', '🇩🇪', 'Deutsch'),
                      _buildLanguageButton('cs', '🇨🇿', 'Čeština'),
                      _buildLanguageButton('fr', '🇫🇷', 'Français'),
                      _buildLanguageButton('it', '🇮🇹', 'Italiano'),
                    ],
                  ),
                            ],
          ),
        ),
        
        const SizedBox(height: 12),
        
        // Sekcja haptyki
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Haptyka',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          Translations.tr(_hapticEnabled ? 'haptic_on' : 'haptic_off'),
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Transform.scale(
                        scale: 0.7,
                        child: Consumer<ThemeProvider>(
                          builder: (context, themeProvider, child) {
                            return Switch(
                              value: _hapticEnabled,
                              onChanged: (value) async {
                                setState(() {
                                  _hapticEnabled = value;
                                });
                                await HapticService.setEnabled(value);
                                if (value) {
                                  await HapticService.mediumImpact();
                                  _showHapticOverlay();
                                }
                              },
                              activeColor: themeProvider.isLightMode 
                                ? const Color(0xFF314478) 
                                : Colors.teal,
                              activeTrackColor: themeProvider.isLightMode 
                                ? const Color(0xFF314478).withOpacity(0.3) 
                                : Colors.teal.withOpacity(0.3),
                              inactiveThumbColor: Colors.grey[400],
                              inactiveTrackColor: Colors.grey[700],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                            ],
          ),
        ),
        
        const SizedBox(height: 12),
        
        // Sekcja heartbeat
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Heartbeat',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              
              // Heartbeat LED
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Heartbeat LED',
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'Pulsowanie na pasku LED',
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodySmall?.color ?? Colors.white54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Transform.scale(
                    scale: 0.7,
                    child: Consumer<ThemeProvider>(
                      builder: (context, themeProvider, child) {
                        return Switch(
                          value: _heartbeatLedEnabled,
                          onChanged: (value) async {
                            setState(() {
                              _heartbeatLedEnabled = value;
                            });
                            await _saveHeartbeatSettings();
                            await BluetoothManager().setHeartbeatLed(value);
                            await HapticService.lightImpact();
                            _showHeartbeatOverlay('LED', value);
                          },
                          activeColor: themeProvider.isLightMode 
                            ? const Color(0xFF314478) 
                            : Colors.teal,
                          activeTrackColor: themeProvider.isLightMode 
                            ? const Color(0xFF314478).withOpacity(0.3) 
                            : Colors.teal.withOpacity(0.3),
                          inactiveThumbColor: Colors.grey[400],
                          inactiveTrackColor: Colors.grey[700],
                        );
                      },
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Heartbeat Pulsators
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Heartbeat Pulsators',
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'Pulsowanie na pulsatorach',
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodySmall?.color ?? Colors.white54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Transform.scale(
                    scale: 0.7,
                    child: Consumer<ThemeProvider>(
                      builder: (context, themeProvider, child) {
                        return Switch(
                          value: _heartbeatPulsatorsEnabled,
                          onChanged: (value) async {
                            setState(() {
                              _heartbeatPulsatorsEnabled = value;
                            });
                            await _saveHeartbeatSettings();
                            await BluetoothManager().setHeartbeatPulsators(value);
                            await HapticService.lightImpact();
                            _showHeartbeatOverlay('Pulsators', value);
                          },
                          activeColor: themeProvider.isLightMode 
                            ? const Color(0xFF314478) 
                            : Colors.teal,
                          activeTrackColor: themeProvider.isLightMode 
                            ? const Color(0xFF314478).withOpacity(0.3) 
                            : Colors.teal.withOpacity(0.3),
                          inactiveThumbColor: Colors.grey[400],
                          inactiveTrackColor: Colors.grey[700],
                        );
                      },
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Power Mode
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tryb zasilania',
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          _powerModeAllowCharging
                            ? 'Pozwala pracować podczas ładowania'
                            : 'Blokuje pracę gdy USB podłączone',
                          style: TextStyle(
                            color: Theme.of(context).textTheme.bodySmall?.color ?? Colors.white54,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Transform.scale(
                    scale: 0.7,
                    child: Consumer<ThemeProvider>(
                      builder: (context, themeProvider, child) {
                        return Switch(
                          value: _powerModeAllowCharging,
                          onChanged: (value) async {
                            setState(() {
                              _powerModeAllowCharging = value;
                            });
                            await _savePowerModeSettings();
                            await HapticService.lightImpact();
                            _showPowerModeOverlay(value);
                          },
                          activeColor: themeProvider.isLightMode 
                            ? const Color(0xFF314478) 
                            : Colors.teal,
                          activeTrackColor: themeProvider.isLightMode 
                            ? const Color(0xFF314478).withOpacity(0.3) 
                            : Colors.teal.withOpacity(0.3),
                          inactiveThumbColor: Colors.grey[400],
                          inactiveTrackColor: Colors.grey[700],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 12),
        
        // Sekcja motywów
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Motyw aplikacji',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Przyciski motywów
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Consumer<ThemeProvider>(
                        builder: (context, themeProvider, child) {
                          final currentTheme = themeProvider.themeMode;
                          final themeText = currentTheme == ThemeMode.light ? 'Motyw jasny' : 'Motyw ciemny';
                          
                          return Text(
                            themeText,
                            style: TextStyle(
                              color: Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white70,
                              fontSize: 14,
                            ),
                          );
                        },
                      ),
                      Row(
                        children: [
                          _buildThemeButton(ThemeMode.light, Icons.wb_sunny),
                          const SizedBox(width: 8),
                          _buildThemeButton(ThemeMode.dark, Icons.nightlight_round),
                        ],
                      ),
                    ],
                  ),
                            ],
          ),
        ),
        
        const SizedBox(height: 12),
        
        // Sekcja resetu presetów
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                                  Text(
                  Translations.tr('app_reset'),
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                                                  child: Text(
                            Translations.tr('restore_factory_settings'),
                            style: TextStyle(
                              color: Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                      ),
                      _ResetPresetButton(),
                    ],
                  ),
                            ],
          ),
        ),
        
        const SizedBox(height: 12),
        
        // Sekcja informacji o aplikacji
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Translations.tr('app_info_section_title'),
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Wersja aplikacji
                  _buildInfoRow(
                    Translations.tr('app_version'),
                    '$_appVersion ($_buildNumber)',
                    Icons.info_outline,
                  ),
                  const SizedBox(height: 8),
                  
                  // System operacyjny
                  _buildInfoRow(
                    Translations.tr('platform'),
                    _platform,
                    Icons.phone_android,
                  ),
                  const SizedBox(height: 8),
                  
                  // Nazwa aplikacji
                  _buildInfoRow(
                    Translations.tr('app_name'),
                    'EMDR EVA',
                    Icons.apps,
                  ),
                            ],
          ),
        ),
        
        const SizedBox(height: 12),
        
        // Sekcja kontaktowa
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    Translations.tr('contact_section_title'),
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Telefon
                  _buildContactRow(
                    Translations.tr('contact_phone'),
                    '+48 534 830 832',
                    Icons.phone,
                    () => _makePhoneCall('534830832'),
                  ),
                  const SizedBox(height: 8),
                  
                  // Email
                  _buildContactRow(
                    Translations.tr('contact_email'),
                    'support@emdrset.pl',
                    Icons.email,
                    () => _sendEmail('support@emdrset.pl'),
                  ),
                  const SizedBox(height: 8),
                  
                  // Strona internetowa
                  _buildContactRow(
                    Translations.tr('contact_website'),
                    'www.emdrset.pl',
                    Icons.language,
                    () => _openWebsite('https://www.emdrset.pl'),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showLanguageOverlay(String languageName) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isLightMode = themeProvider.isLightMode;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          Translations.tr('language_selected'),
          style: TextStyle(
            color: isLightMode ? Colors.black87 : Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        backgroundColor: Colors.grey[400],
        duration: const Duration(milliseconds: 1500),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildLanguageButton(String languageCode, String number, String languageName) {
    final isActive = _selectedLanguage == languageCode;
    
    Color backgroundColor = Theme.of(context).cardColor;

    return GestureDetector(
      onTap: () async {
        await HapticService.lightImpact();
        setState(() {
          _selectedLanguage = languageCode;
        });
        Translations.setLanguage(languageCode);
        
        // Pokaż overlay o zmianie języka
        _showLanguageOverlay(languageName);
      },
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive ? Theme.of(context).primaryColor : Colors.transparent,
            width: 2,
          ),
          boxShadow: isActive ? [
            BoxShadow(
              color: Theme.of(context).primaryColor.withOpacity(0.5),
              blurRadius: 8,
              spreadRadius: 2,
            ),
          ] : [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          number,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String title, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white70, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            '$title: $value',
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white70,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContactRow(String title, String value, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: () async {
        await HapticService.lightImpact();
        onTap();
      },
              child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(icon, color: Theme.of(context).primaryColor, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      value,
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: Theme.of(context).primaryColor,
                size: 16,
              ),
            ],
          ),
        ),
    );
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      _showPhoneErrorDialog(phoneNumber);
    }
  }

  Future<void> _sendEmail(String emailAddress) async {
    final Uri launchUri = Uri(
      scheme: 'mailto',
      path: emailAddress,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      _showEmailErrorDialog(emailAddress);
    }
  }

  Future<void> _openWebsite(String url) async {
    final Uri launchUri = Uri.parse(url);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      _showWebsiteErrorDialog(url);
    }
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(Translations.tr('copied_to_clipboard', {'item': label})),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showWebsiteErrorDialog(String url) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(Translations.tr('website_error_title')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(Translations.tr('website_error_message', {'url': url})),
              const SizedBox(height: 16),
              Text(Translations.tr('website_error_suggestions')),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: Text(Translations.tr('copy_url')),
              onPressed: () {
                _copyToClipboard(url, Translations.tr('website'));
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(Translations.tr('ok')),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _showPhoneErrorDialog(String phoneNumber) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(Translations.tr('phone_call_error_title')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(Translations.tr('phone_call_error_message', {'phone': phoneNumber})),
              const SizedBox(height: 16),
              Text(Translations.tr('phone_call_error_suggestions')),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: Text(Translations.tr('copy_phone')),
              onPressed: () {
                _copyToClipboard(phoneNumber, Translations.tr('phone'));
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(Translations.tr('ok')),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _showEmailErrorDialog(String emailAddress) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(Translations.tr('email_error_title')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(Translations.tr('email_error_message', {'email': emailAddress})),
              const SizedBox(height: 16),
              Text(Translations.tr('email_error_suggestions')),
            ],
          ),
          actions: <Widget>[
            TextButton(
              child: Text(Translations.tr('copy_email')),
              onPressed: () {
                _copyToClipboard(emailAddress, Translations.tr('email'));
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(Translations.tr('open_browser')),
              onPressed: () {
                _openWebsite('mailto:$emailAddress');
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text(Translations.tr('ok')),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _showHapticOverlay() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          Translations.tr('haptic_overlay'),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        backgroundColor: Colors.green,
        duration: const Duration(milliseconds: 1500),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildThemeButton(ThemeMode themeMode, IconData icon) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        final isActive = themeProvider.themeMode == themeMode;
        
        Color backgroundColor = Theme.of(context).cardColor;
        Color borderColor = isActive ? Theme.of(context).primaryColor : Colors.transparent;

        return GestureDetector(
          onTap: () async {
            await HapticService.lightImpact();
            await themeProvider.setThemeMode(themeMode);
            
            // Pokaż overlay o zmianie motywu
            final label = themeMode == ThemeMode.light ? 'Jasny' : 'Ciemny';
            _showThemeOverlay(label);
          },
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: borderColor,
                width: 2,
              ),
              boxShadow: isActive ? [
                BoxShadow(
                  color: Theme.of(context).primaryColor.withOpacity(0.5),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ] : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 2,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Icon(
              icon,
              size: 20,
              color: Theme.of(context).iconTheme.color,
            ),
          ),
        );
      },
    );
  }

  void _showThemeOverlay(String themeName) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isLightMode = themeProvider.isLightMode;
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Motyw zmieniony na: $themeName',
          style: TextStyle(
            color: isLightMode ? Colors.black87 : Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        backgroundColor: Colors.grey[400],
        duration: const Duration(milliseconds: 1500),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
  
  void _showHeartbeatOverlay(String type, bool enabled) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isLightMode = themeProvider.isLightMode;
    final status = enabled ? 'włączone' : 'wyłączone';
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Heartbeat $type: $status',
          style: TextStyle(
            color: isLightMode ? Colors.black87 : Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        backgroundColor: enabled ? Colors.green : Colors.orange,
        duration: const Duration(milliseconds: 1500),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
} 

class _ResetPresetButton extends StatefulWidget {
  @override
  State<_ResetPresetButton> createState() => _ResetPresetButtonState();
}

class _ResetPresetButtonState extends State<_ResetPresetButton> {
  bool _pressed = false;

  void _onTapDown(TapDownDetails details) {
    setState(() => _pressed = true);
  }

  void _onTapUp(TapUpDetails details) async {
    setState(() => _pressed = false);
    await _resetPresets();
  }

  void _onTapCancel() {
    setState(() => _pressed = false);
  }

  Future<void> _resetPresets() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[100],
        title: Text(
          Translations.tr('app_reset_title'),
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          Translations.tr('app_reset_message'),
          style: TextStyle(
            color: Colors.black87,
            fontSize: 14,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              Translations.tr('cancel'),
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              Translations.tr('ok'),
              style: TextStyle(
                color: const Color(0xFF314478),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: CircularProgressIndicator()),
      );
      final success = await PresetService().resetToDefaults();
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
              ? Translations.tr('reset_presets_success')
              : Translations.tr('reset_presets_error'),
          ),
          backgroundColor: success ? Colors.green : Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
              child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _pressed ? Theme.of(context).primaryColor : Colors.transparent,
              width: 2,
            ),
            boxShadow: _pressed
                ? [
                    BoxShadow(
                      color: Theme.of(context).primaryColor.withOpacity(0.5),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          child: Icon(
            Icons.restore,
            color: Theme.of(context).iconTheme.color ?? Colors.white,
            size: 24,
          ),
        ),
    );
  }
} 