# EMDR EVA - Flutter App

Aplikacja Flutter do kontroli podwójnego pulsatora ESP32 via BLE.

## 🚧 TODO - Synchronizacja cykli

**Problem:** Aplikacja nie liczy poprawnie cykli EMDR.

**Rozwiązanie:** Synchronizacja przez dodatkowy sygnał START co 10 cykli.
- Wykorzystuje istniejącą logikę ESP32
- Nie wymaga zmian w kodzie ESP32
- Niezauważalna dla użytkownika

**Szczegóły:** Patrz `SYNCHRONIZATION_IDEAS.md`

## Funkcjonalności

### Ekran główny
- Kontrola START/STOP sesji
- Regulacja prędkości (400-4000ms)
- Licznik cykli/czasu z limitami
- Wyświetlanie parametrów pulsatora (INT, ACT, TYPE)

### Ustawienia limitera
- Tryb cykli lub czasu
- Ustawianie limitów przez gesty przeciągania
- Aktywacja/dezaktywacja limitera

### Ustawienia pulsatora
- Intensywność (INT): 10-100%
- Czas aktywacji (ACT): 50-500ms
- Typ pulsacji (TYPE): S, XL

### Klawisze pamięci (6 presetów)
- **Krótkie naciśnięcie**: Wczytaj preset (jeśli nie jest pusty)
- **Długie naciśnięcie**: Zapisz aktualne ustawienia jako preset (nadpisuje istniejący)

### Kolory klawiszy pamięci
- **Szary**: Preset (zapisany lub pusty)
- **Zielony**: Aktualnie wczytany preset

## Komunikacja BLE

Aplikacja wysyła komendy do ESP32:
- `START` - rozpoczęcie pulsacji
- `STOP` - zatrzymanie pulsacji
- `INT` - ustawienie intensywności
- `ACT` - ustawienie czasu aktywacji
- `TYPE` - ustawienie typu pulsacji

## Instalacja i uruchomienie

1. Zainstaluj Flutter SDK
2. Sklonuj repozytorium
3. Uruchom `flutter pub get`
4. Uruchom `flutter run`

## Obsługiwane platformy

- Android
- iOS
- Windows
- Linux
- macOS
- Web
