# Architektura Systemu Dual Pulsator z Konfiguracją przez BLE

## Przegląd systemu

System składa się z aplikacji Flutter (master) oraz dwóch identycznych kontrolerów pulsatorów (slave), które są konfigurowane przez BLE do pełnienia ról lewego i prawego pulsatora.

## Komponenty systemu

### 1. Aplikacja Flutter (Master)
- **Platforma**: Android/iOS
- **Funkcje**:
  - Skanowanie i łączenie z kontrolerami BLE
  - Konfiguracja ról urządzeń (lewy/prawy pulsator)
  - Synchronizacja pulsatorów (naprzemienne działanie)
  - Sterowanie lampą LED
  - Odtwarzanie dźwięków w słuchawkach
  - Zliczanie cykli w aplikacji

### 2. Kontrolery Pulsatorów (Slave)
- **Platforma**: ESP32
- **Ilość**: 2 identyczne urządzenia
- **Funkcje**:
  - Odbieranie komend START przez BLE
  - Sterowanie pulsatorami (intensywność, czas aktywacji)
  - Lampki statusu (czerwona/zielona/niebieska)
  - Zapisywanie roli w EEPROM

### 3. Lampa LED (Opcjonalna)
- **Platforma**: ESP32
- **Funkcje**:
  - Synchronizacja z pulsatorami
  - Różne wzorce migania
  - Sterowanie jasnością

## Przepływ konfiguracji urządzeń

### Krok 1: Włączenie kontrolerów
```
Lewy kontroler:  🔴 Czerwona lampka (oczekiwanie na konfigurację)
Prawy kontroler: 🔴 Czerwona lampka (oczekiwanie na konfigurację)
```

### Krok 2: Uruchomienie aplikacji
- Aplikacja skanuje urządzenia BLE
- Znajduje kontrolery o nazwie "DUAL_PULSATOR_CONTROLLER"
- Wyświetla ekran konfiguracji ról

### Krok 3: Nadanie ról
```
Aplikacja -> Lewy kontroler: "SET_ROLE:LEFT"
Lewy kontroler:  🟢 Zielona lampka (skonfigurowany jako LEWY)

Aplikacja -> Prawy kontroler: "SET_ROLE:RIGHT"  
Prawy kontroler: 🔵 Niebieska lampka (skonfigurowany jako PRAWY)
```

### Krok 4: Zapisywanie konfiguracji
- Każdy kontroler zapisuje swoją rolę w EEPROM
- Przy kolejnych uruchomieniach automatycznie przyjmuje zapisaną rolę
- Lampka statusu pokazuje aktualną rolę

## Protokół komunikacji BLE

### Komendy wysyłane do kontrolerów:
```
"START"                    // Uruchom pojedynczy impuls
"SET_INTENSITY:80"        // Ustaw intensywność 80%
"SET_ACTIVATION_TIME:100" // Ustaw czas aktywacji 100ms
"SET_ROLE:LEFT"           // Ustaw rolę jako lewy pulsator
"SET_ROLE:RIGHT"          // Ustaw rolę jako prawy pulsator
"RESET_ROLE"              // Resetuj konfigurację roli
```

### Komendy dla lampy LED:
```
"LED_ON"                  // Włącz lampę
"LED_OFF"                 // Wyłącz lampę
"LED_PATTERN:1"           // Wzorzec 1 (synchronizowany z pulsatorami)
"LED_BRIGHTNESS:80"       // Ustaw jasność 80%
```

## Synchronizacja pulsatorów

### Schemat działania:
```
Okres: 400ms
|----200ms----|----200ms----|
L             R             L
💡            💡            💡 (lampa LED)
```

### Implementacja w aplikacji:
1. **Timer główny** - co 400ms wysyła komendę START do lewego pulsatora
2. **Timer opóźniony** - co 400ms z opóźnieniem 200ms wysyła START do prawego pulsatora
3. **Synchronizacja dźwięków** - lewy kanał z lewym pulsatorem, prawy z prawym
4. **Synchronizacja lampy** - włączenie na początku każdego cyklu

## Zliczanie cykli

### Strategia: Zliczanie w aplikacji
- Aplikacja wysyła komendę START i liczy cykl lokalnie
- Brak potwierdzeń z urządzeń (opcjonalne w trybie debug)
- Zalety:
  - Szybkość działania
  - Prostota implementacji
  - Niezawodność przy dobrej łączności BLE

### Implementacja:
```dart
class DualPulsatorController {
  int _leftCycles = 0;
  int _rightCycles = 0;
  
  void sendLeftPulsator() {
    sendStartCommand(leftPulsator);
    _leftCycles++;
    playSoundLeft();
  }
  
  void sendRightPulsator() {
    sendStartCommand(rightPulsator);
    _rightCycles++;
    playSoundRight();
  }
}
```

## Lampki statusu kontrolerów

### Kolory i znaczenia:
- **🔴 Czerwona**: Oczekiwanie na konfigurację roli
- **🟢 Zielona**: Skonfigurowany jako lewy pulsator
- **🔵 Niebieska**: Skonfigurowany jako prawy pulsator
- **🟡 Żółta**: Błąd komunikacji BLE

### Reset konfiguracji:
- Długie przytrzymanie przycisku (3+ sekundy) resetuje rolę
- Kontroler wraca do stanu oczekiwania (czerwona lampka)

## Zalety architektury

### Produkcyjne:
- **Jedna produkcja** - wszystkie kontrolery identyczne
- **Elastyczność** - można zmienić rolę później
- **Bezpieczeństwo** - wizualna informacja o statusie

### Techniczne:
- **Skalowalność** - łatwo dodać więcej urządzeń
- **Niezawodność** - BLE na krótkie dystanse
- **Synchronizacja** - precyzyjne sterowanie timingiem
- **Prostota** - jeden kod dla wszystkich kontrolerów

### Użytkownika:
- **Intuicyjność** - kolory wskazują role
- **Automatyzacja** - aplikacja sama konfiguruje
- **Wizualna informacja** - status na urządzeniach

## Rozszerzenia w przyszłości

### Dodatkowe urządzenia:
- Więcej pulsatorów (przedni/tylny)
- Dodatkowe lampy LED
- Czujniki (temperatura, wilgotność)

### Zaawansowane funkcje:
- Różne wzorce synchronizacji
- Indywidualne parametry per urządzenie
- Tryby asymetryczne (różne okresy)
- Zapisywanie i odtwarzanie sekwencji

## Wymagania techniczne

### Kontrolery ESP32:
- Bluetooth Low Energy (BLE)
- EEPROM do zapisywania konfiguracji
- 3 diody LED (RGB) do statusu
- Przycisk do resetu konfiguracji
- Wyjścia do sterowania pulsatorami

### Aplikacja Flutter:
- Obsługa BLE (flutter_blue_plus)
- Timer do synchronizacji
- Audio playback (just_audio)
- UI do konfiguracji urządzeń

### Komunikacja:
- UUID serwisu: standardowe BLE
- Charakterystyka: tekstowe komendy
- Szybkość: 400-4000ms okres
- Zasięg: do 10m (pomieszczenie) 