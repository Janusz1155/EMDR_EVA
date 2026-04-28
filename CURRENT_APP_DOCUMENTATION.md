# Dokumentacja Bieżącej Aplikacji EMDR EVA

## Przegląd aplikacji

Aplikacja EMDR EVA to aplikacja Flutter do sterowania pulsatorami EMDR przez Bluetooth Low Energy (BLE). Obecna wersja obsługuje pojedynczy kontroler pulsatorów z funkcjami audio i presets.

## TODO - Synchronizacja cykli

**Problem:** Aplikacja nie liczy poprawnie cykli EMDR, ponieważ nie odbiera powiadomień z ESP32 o aktualnym stanie licznika.

**Rozwiązanie:** Synchronizacja przez dodatkowy sygnał START co 10 cykli.
- Wykorzystuje istniejącą logikę ESP32
- Nie wymaga zmian w kodzie ESP32
- Naturalna i prosta synchronizacja
- Niezauważalna dla użytkownika

**Szczegóły:** Patrz plik `SYNCHRONIZATION_IDEAS.md`

## Struktura projektu

### Główne katalogi:
```
lib/
├── main.dart                    # Punkt wejścia aplikacji
├── screens/                     # Ekrany aplikacji
│   ├── home_screen.dart         # Główny ekran roboczy
│   ├── pulsator_settings_screen.dart
│   ├── limiter_settings_screen.dart
│   └── headphones_settings_screen.dart
├── widgets/                     # Komponenty UI
│   ├── start_stop_controller.dart
│   ├── preset_buttons.dart
│   └── ble_overlay.dart
├── services/                    # Serwisy aplikacji
│   ├── bluetooth_service.dart
│   ├── audio_service.dart
│   ├── preset_service.dart
│   ├── battery_service.dart
│   └── permission_service.dart
└── models/                      # Modele danych
    └── preset.dart
```

## Główne komponenty

### 1. HomeScreen (lib/screens/home_screen.dart)

**Funkcje:**
- Główny ekran roboczy aplikacji
- Wyświetlanie licznika cykli/czasu
- Panel kontrolny z ikonami urządzeń
- Integracja z wszystkimi serwisami

**Kluczowe elementy UI:**
- Pasek statusu z nazwą aplikacji i ikonami baterii/Bluetooth
- Panel ikon: ręka (pulsatory), słuchawki, lampa LED, WiFi (BLE), ustawienia, power
- Licznik/metronom (cykle lub czas)
- Kontroler START/STOP z regulacją prędkości
- Parametry pulsatora (INT, ACT, TYPE)
- Klawisze presetów (6 klawiszy)

**Zmienne stanu:**
```dart
bool limiterActive = true;
bool setsMode = true;
int cyclesLimit = 0;
int minutesLimit = 0;
int secondsLimit = 0;
int currentCycle = 0;
int elapsedSeconds = 0;
int intensity = 100;
int activationTime = 100;
String pulsationType = 'S';
bool headphonesEnabled = true;
int headphonesVolume = 50;
String headphonesSoundType = 'click1';
```

### 2. StartStopController (lib/widgets/start_stop_controller.dart)

**Funkcje:**
- Sterowanie pulsatorami (START/STOP)
- Regulacja prędkości (400-4000ms)
- Zliczanie cykli w aplikacji
- Synchronizacja z dźwiękami

**Kluczowe funkcje:**
```dart
void _start() {
  // Wysyła komendę START do ESP32
  // Uruchamia timer dla cyklicznych komend
  // Odtwarza dźwięki naprzemiennie (lewy/prawy kanał)
}

void _stop() {
  // Wysyła komendę STOP do ESP32
  // Zatrzymuje timery
  // Resetuje liczniki
}
```

**Synchronizacja dźwięków:**
- Naprzemienne odtwarzanie w lewym i prawym kanale
- Synchronizacja z komendami START
- Integracja z AudioService

### 3. BluetoothService (lib/services/bluetooth_service.dart)

**Funkcje:**
- Skanowanie i łączenie z urządzeniami BLE
- Komunikacja z ESP32
- Zarządzanie statusem połączenia

**Kluczowe metody:**
```dart
Future<void> scanAndConnect() async {
  // Skanuje urządzenia o nazwie "DUAL_PULSATOR_CONTROLLER"
  // Automatycznie łączy się z pierwszym znalezionym
}

Future<void> sendStartCommand() async {
  // Wysyła komendę "START" do ESP32
}

Future<void> sendStopCommand() async {
  // Wysyła komendę "STOP" do ESP32
}
```

**Protokół komunikacji:**
- UUID serwisu: `4fafc201-1fb5-459e-8fcc-c5c9c331914b`
- UUID charakterystyki: `beb5483e-36e1-4688-b7f5-ea07361b26a8`
- Komendy tekstowe: "START", "STOP", "SET_INTENSITY", "SET_ACTIVATION_TIME"

### 4. AudioService (lib/services/audio_service.dart)

**Funkcje:**
- Odtwarzanie dźwięków w słuchawkach
- Sterowanie głośnością
- Wybór typu dźwięku (4 predefiniowane + plik użytkownika)
- Naprzemienne odtwarzanie w kanałach stereo

**Obsługiwane dźwięki:**
- click1.wav, click2.wav, beep1.wav, beep2.wav
- Pliki użytkownika (WAV, MP3)

**Kluczowe metody:**
```dart
Future<void> playSoundLeft() async {
  // Odtwarza dźwięk w lewym kanale
}

Future<void> playSoundRight() async {
  // Odtwarza dźwięk w prawym kanale
}

Future<void> playSoundCenter() async {
  // Odtwarza dźwięk w centrum
}
```

### 5. PresetService (lib/services/preset_service.dart)

**Funkcje:**
- Zarządzanie presetami (6 klawiszy)
- Zapisywanie/ładowanie konfiguracji
- Persystencja w SharedPreferences

**Model Preset:**
```dart
class Preset {
  String name;
  bool limiterActive;
  bool setsMode;
  int cyclesLimit;
  int minutesLimit;
  int secondsLimit;
  int speedStep;
  int intensity;
  int activationTime;
  String pulsationType;
}
```

**Funkcjonalności:**
- Długie przytrzymanie: zapisz aktualne ustawienia
- Krótkie naciśnięcie: załaduj preset
- Kolor zielony: aktywny preset
- Kolor szary: nieaktywny preset

### 6. Ekrany ustawień

#### PulsatorSettingsScreen
- Regulacja intensywności (0-100%)
- Regulacja czasu aktywacji (50-500ms)
- Wybór typu pulsacji (S, D, A)

#### LimiterSettingsScreen
- Tryb cykli vs czas
- Ustawienie limitu cykli (0-999)
- Ustawienie limitu czasu (minuty + sekundy)

#### HeadphonesSettingsScreen
- Włącz/wyłącz słuchawki
- Regulacja głośności (0-100%)
- Wybór typu dźwięku
- Wybór pliku użytkownika

## Konfiguracja aplikacji

### pubspec.yaml
```yaml
dependencies:
  flutter_blue_plus: ^1.31.15
  shared_preferences: ^2.2.2
  permission_handler: ^11.3.1
  file_picker: ^8.0.0+1
  just_audio: ^0.9.36

assets:
  - assets/sounds/
  - assets/images/
```

### AndroidManifest.xml
- Orientacja: portrait (pionowa)
- Keep screen on: true
- Permissions: BLUETOOTH, BLUETOOTH_ADMIN, ACCESS_FINE_LOCATION

### iOS Info.plist
- Orientacja: portrait
- Permissions: NSBluetoothAlwaysUsageDescription

## Przepływ działania

### 1. Uruchomienie aplikacji
```
main.dart -> HomeScreen -> BluetoothService.scanAndConnect()
```

### 2. Konfiguracja urządzeń
```
Użytkownik -> PulsatorSettingsScreen -> Ustawienia -> HomeScreen
Użytkownik -> LimiterSettingsScreen -> Limity -> HomeScreen
Użytkownik -> HeadphonesSettingsScreen -> Audio -> HomeScreen
```

### 3. Uruchomienie sesji
```
START -> StartStopController._start() -> 
  Timer.periodic() -> BluetoothService.sendStartCommand() -> 
  AudioService.playSoundAlternating()
```

### 4. Zatrzymanie sesji
```
STOP -> StartStopController._stop() -> 
  BluetoothService.sendStopCommand() -> 
  Reset liczników
```

## Status połączenia BLE

### Wskaźniki wizualne:
- **Ikona WiFi** (Bluetooth): 
  - Czerwona: brak połączenia
  - Zielona: połączony
- **Overlay BLE**: szczegółowy status połączenia
- **Status tekstowy**: informacje o urządzeniu

### Automatyczne łączenie:
- Skanowanie przy starcie aplikacji
- Automatyczne łączenie z "DUAL_PULSATOR_CONTROLLER"
- Próba ponownego połączenia przy utracie łączności

## Obsługiwane platformy

### Android:
- API 21+ (Android 5.0+)
- Bluetooth Low Energy
- Permissions: BLUETOOTH, ACCESS_FINE_LOCATION

### iOS:
- iOS 12.0+
- Bluetooth Low Energy
- Permissions: NSBluetoothAlwaysUsageDescription

### Web:
- Częściowa obsługa (bez BLE)
- Mock BLE service dla testów UI

## Ograniczenia bieżącej wersji

### Funkcjonalne:
- Obsługuje tylko jeden kontroler pulsatorów
- Brak sterowania lampą LED
- Brak konfiguracji ról urządzeń
- Brak obsługi wielu urządzeń BLE

### Techniczne:
- Zliczanie cykli tylko w aplikacji (brak potwierdzeń)
- Brak obsługi błędów komunikacji BLE
- Brak automatycznego reconnect przy utracie łączności
- Brak walidacji parametrów urządzenia

## Planowane rozszerzenia

### Krótkoterminowe:
- Implementacja sterowania lampą LED
- Dodanie obsługi błędów BLE
- Ulepszenie UI/UX

### Średnioterminowe:
- Obsługa dwóch kontrolerów pulsatorów
- Konfiguracja ról urządzeń
- Zaawansowane tryby synchronizacji

### Długoterminowe:
- Obsługa wielu urządzeń
- Zaawansowane wzorce pulsacji
- Integracja z chmurą (presets, statystyki) 