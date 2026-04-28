import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'services/bluetooth_service.dart';
import 'services/battery_service.dart';
import 'services/haptic_service.dart';
import 'services/preset_service.dart';
import 'services/theme_provider.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set preferred orientations to portrait only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Keep screen on
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  
  await SharedPreferences.getInstance();
  
  // Initialize Bluetooth service (with error handling to prevent crashes)
  try {
    await BluetoothManager().initialize();
  } catch (e) {
    print('Error initializing Bluetooth: $e');
    // Continue app startup even if Bluetooth fails
  }
  
  // Initialize Battery service
  try {
    BatteryService().initialize();
  } catch (e) {
    print('Error initializing Battery service: $e');
  }
  
  // Initialize Haptic service
  try {
    await HapticService.initialize();
  } catch (e) {
    print('Error initializing Haptic service: $e');
  }
  
  // Initialize default presets on first run
  await _initializeDefaultPresets();
  
  // Initialize theme provider
  final themeProvider = ThemeProvider();
  await themeProvider.initialize();
  
  runApp(EMDRApp(themeProvider: themeProvider));
}

Future<void> _initializeDefaultPresets() async {
  try {
    final isFirstRun = await PresetService().isFirstRun();
    if (isFirstRun) {
      print('First run detected - setting default presets');
      final success = await PresetService().setDefaultPresets();
      if (success) {
        await PresetService().markAsNotFirstRun();
        print('Default presets initialized successfully');
      } else {
        print('Failed to initialize default presets');
      }
    } else {
      print('Not first run - skipping default presets');
    }
  } catch (e) {
    print('Error initializing default presets: $e');
  }
}

class EMDRApp extends StatelessWidget {
  final ThemeProvider themeProvider;
  
  const EMDRApp({super.key, required this.themeProvider});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => themeProvider,
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'EMDR-EVA',
            theme: ThemeProvider.lightTheme,
            darkTheme: ThemeProvider.darkTheme,
            themeMode: themeProvider.themeMode,
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
