# Przewodnik Przygotowania EMDR EVA dla iOS

## Wymagania systemowe

### macOS:
- **macOS 10.15+** (Catalina lub nowszy)
- **Xcode 12.0+** (najlepiej najnowsza wersja)
- **CocoaPods** (do zarządzania zależnościami)

### iOS:
- **iOS 12.0+** (minimum)
- **iPhone/iPad** z Bluetooth Low Energy

## Krok 1: Instalacja narzędzi

### 1.1 Sprawdź Flutter
```bash
flutter doctor
```
Upewnij się, że wszystkie komponenty są zainstalowane i działają poprawnie.

### 1.2 Zainstaluj Xcode
- Pobierz z App Store lub [developer.apple.com](https://developer.apple.com/xcode/)
- Uruchom i zaakceptuj licencję
- Zainstaluj dodatkowe komponenty jeśli wymagane

### 1.3 Zainstaluj CocoaPods
```bash
sudo gem install cocoapods
```

## Krok 2: Konfiguracja projektu

### 2.1 Sprawdź Info.plist
Plik `ios/Runner/Info.plist` powinien zawierać:

```xml
<key>CFBundleDisplayName</key>
<string>EMDR EVA</string>

<key>NSBluetoothAlwaysUsageDescription</key>
<string>Aplikacja potrzebuje dostępu do Bluetooth do komunikacji z kontrolerem ESP32</string>

<key>NSBluetoothPeripheralUsageDescription</key>
<string>Aplikacja potrzebuje dostępu do Bluetooth do komunikacji z kontrolerem ESP32</string>

<key>NSLocationWhenInUseUsageDescription</key>
<string>Aplikacja potrzebuje dostępu do lokalizacji do wyszukiwania urządzeń Bluetooth</string>

<key>NSMicrophoneUsageDescription</key>
<string>Aplikacja potrzebuje dostępu do mikrofonu do odtwarzania dźwięków</string>

<key>UISupportedInterfaceOrientations</key>
<array>
    <string>UIInterfaceOrientationPortrait</string>
</array>
```

### 2.2 Sprawdź Bundle Identifier
W Xcode, otwórz projekt i sprawdź:
- **Bundle Identifier**: `com.yourcompany.emdr_eva`
- **Version**: `1.0.0`
- **Build**: `1`

## Krok 3: Instalacja zależności

### 3.1 Zainstaluj Flutter dependencies
```bash
flutter pub get
```

### 3.2 Zainstaluj iOS dependencies
```bash
cd ios
pod install
cd ..
```

## Krok 4: Konfiguracja Xcode

### 4.1 Otwórz projekt w Xcode
```bash
open ios/Runner.xcworkspace
```

### 4.2 Sprawdź ustawienia projektu
1. **Target Runner** → **General**
   - **Display Name**: EMDR EVA
   - **Bundle Identifier**: com.yourcompany.emdr_eva
   - **Deployment Target**: iOS 12.0

2. **Signing & Capabilities**
   - **Team**: Wybierz swój Apple Developer Team
   - **Bundle Identifier**: com.yourcompany.emdr_eva

### 4.3 Dodaj uprawnienia
W **Signing & Capabilities** dodaj:
- **Background Modes** → **Uses Bluetooth LE accessories**
- **Access WiFi Information** (jeśli potrzebne)

## Krok 5: Testowanie na symulatorze

### 5.1 Uruchom na symulatorze
```bash
flutter run -d ios
```

**Uwaga**: BLE nie działa na symulatorze iOS. Użyj prawdziwego urządzenia do testowania funkcji Bluetooth.

## Krok 6: Testowanie na urządzeniu

### 6.1 Podłącz iPhone/iPad
- Podłącz urządzenie przez USB
- Ufaj komputerowi na urządzeniu
- W Xcode: **Window** → **Devices and Simulators**

### 6.2 Uruchom na urządzeniu
```bash
flutter run -d [device_id]
```

### 6.3 Sprawdź uprawnienia
Na urządzeniu:
1. **Ustawienia** → **Prywatność i bezpieczeństwo** → **Bluetooth**
2. Włącz dla EMDR EVA
3. **Ustawienia** → **Prywatność i bezpieczeństwo** → **Lokalizacja**
4. Ustaw na "Podczas używania aplikacji"

## Krok 7: Rozwiązywanie problemów

### 7.1 Błędy kompilacji
```bash
# Wyczyść cache
flutter clean
flutter pub get
cd ios && pod install && cd ..

# Sprawdź wersje
flutter --version
xcodebuild -version
```

### 7.2 Problemy z BLE
- Sprawdź czy Bluetooth jest włączony
- Sprawdź uprawnienia w Ustawieniach
- Uruchom ponownie aplikację
- Sprawdź logi w Xcode Console

### 7.3 Problemy z dźwiękiem
- Sprawdź czy urządzenie nie jest w trybie cichym
- Sprawdź głośność systemową
- Sprawdź uprawnienia mikrofonu

## Krok 8: Przygotowanie do App Store

### 8.1 Konfiguracja Release
1. **Product** → **Scheme** → **Edit Scheme**
2. **Run** → **Info** → **Build Configuration**: Release

### 8.2 Archive aplikacji
1. **Product** → **Archive**
2. **Distribute App**
3. **App Store Connect**
4. **Upload**

### 8.3 Wymagania App Store
- **Privacy Policy URL**
- **App Store Connect** → **App Information**
- **Screenshots** (różne rozmiary)
- **App Description**
- **Keywords**

## Krok 9: Optymalizacja

### 9.1 Rozmiar aplikacji
```bash
# Sprawdź rozmiar
flutter build ios --analyze-size

# Optymalizuj assets
flutter build ios --release
```

### 9.2 Wydajność
- Testuj na starszych urządzeniach
- Sprawdź zużycie baterii
- Monitoruj pamięć w Xcode Instruments

## Krok 10: Deployment

### 10.1 TestFlight
1. **App Store Connect** → **My Apps**
2. **EMDR EVA** → **TestFlight**
3. **Internal Testing** lub **External Testing**

### 10.2 App Store
1. **App Store Connect** → **My Apps**
2. **EMDR EVA** → **App Store**
3. **Prepare for Submission**
4. **Submit for Review**

## Przydatne komendy

```bash
# Sprawdź urządzenia
flutter devices

# Uruchom na konkretnym urządzeniu
flutter run -d [device_id]

# Build dla iOS
flutter build ios --release

# Pod install
cd ios && pod install && cd ..

# Clean i rebuild
flutter clean && flutter pub get
```

## Wsparcie

### Dokumentacja:
- [Flutter iOS Deployment](https://docs.flutter.dev/deployment/ios)
- [Apple Developer](https://developer.apple.com/)
- [Xcode Documentation](https://developer.apple.com/xcode/)

### Narzędzia:
- **Xcode**: IDE dla iOS
- **Instruments**: Profiling i debugowanie
- **Simulator**: Testowanie UI
- **TestFlight**: Beta testing 