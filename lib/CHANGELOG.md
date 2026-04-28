# TODO

- Jasna wersja UI (light mode):
  - Lepsza czytelność w jasnym otoczeniu (np. na zewnątrz, w biurze)
  - Użytkownicy mają wybór zgodnie z własnymi preferencjami
  - Spójność z systemowym motywem urządzenia (Android/iOS/Web)
  - Może być bardziej przyjazna dla osób z niektórymi wadami wzroku
- Jak wdrożyć w Flutterze:
  - Wykorzystać ThemeData i obsługę trybu jasnego/ciemnego w MaterialApp
  - Dodać przełącznik motywu w ustawieniach lub automatycznie wykrywać motyw systemowy
  - Zadbać o odpowiedni kontrast i czytelność wszystkich elementów (teksty, ikony, tła, przyciski)
- Przykładowy plan wdrożenia:
  1. Zdefiniować jasny motyw (ThemeData.light()) z własnymi kolorami
  2. Dodać obsługę wyboru motywu w ustawieniach aplikacji
  3. Przetestować UI pod kątem kontrastu i czytelności
  4. Zadbać o spójność ikon, przycisków i komunikatów w obu trybach

---

# CHANGELOG

## [2025-07-21 11:26] - Ujednolicenie UI ustawień, kontakt, obsługa POWER

### Ujednolicenie wyglądu ustawień:
- Odstępy między kontenerami jak na ekranie głównym (2px, na końcu 16px)
- Czcionki tytułów sekcji (język, info, kontakt) jak w sekcji haptyki (16px, bold)
- Usunięcie zbędnych kontenerów informacyjnych na dole

### Tłumaczenia i sekcje:
- Tłumaczenia tytułów i etykiet sekcji: język, informacje o aplikacji, kontakt
- Nowe klucze tłumaczeń dla kontaktu (telefon, e-mail, strona www)
- Aktualizacja danych kontaktowych (emdrset.pl)

### Klawisz POWER:
- Overlay z potwierdzeniem wyłączenia kontrolera i aplikacji (tłumaczenia dla wszystkich języków)
- Wysłanie komendy SLEEP do kontrolera
- Zamknięcie aplikacji po potwierdzeniu
- Aktualizacja komunikatu: "Czy na pewno chcesz wyłączyć kontroler i aplikację?"

---

## [2024-12-19 16:45] - Dopracowanie sekwencji BLE - nawiązywanie i obsługa utraty połączenia

### Implementacja dwóch sekwencji komunikatów:
- **Pierwsza sekwencja** (start aplikacji): "Szukam kontrolera..." → "Nie znaleziono kontrolera..."
- **Druga sekwencja** (utrata połączenia): "Kontroler rozłączony..." → "Szukam kontrolera..."
- **Rozróżnienie kontekstu** za pomocą flagi `_wasConnected`
- **Jeden fragment kodu** dla obu sekwencji z różnymi komunikatami

### Dodanie paczki marquee:
- **Przewijanie długich komunikatów** - tylko gdy tekst > 30 znaków
- **Prędkość przewijania 45px/s** - pozwala na 2 pełne przewinięcia w 25s
- **Płynne animacje** z przyspieszaniem i zwalnianiem

### Ulepszenia interfejsu:
- **Kręcące się kółko (16px)** obok "Szukam kontrolera..."
- **Kolory komunikatów**: czerwony dla błędów/rozłączenia, żółty dla wyszukiwania
- **Timing komunikatów**: 12s + 25s z odpowiednimi pauzami

### Naprawki techniczne:
- **Zarządzanie timerami** - anulowanie starych przed ustawieniem nowych
- **Przechowywanie timerów** w zmiennych - unikanie garbage collection
- **Logi debugowania** - śledzenie sekwencji połączeń

## [2025-07-20 06:53] - Usunięcie niepotrzebnego klawisza BLE i poprawki przycisków presetów

### Uproszczenie interfejsu:
- **Usunięto klawisz BLE** z górnego paska - niepotrzebny, bo połączenie jest automatyczne
- **Czystszy design** - mniej elementów rozpraszających uwagę
- **Ikona BLE obok baterii** wystarcza jako wskaźnik stanu połączenia

### Poprawki przycisków presetów:
- **Przyciski 1-6** na ekranie głównym - wszystkie ładują presety (usunięto sprzężenie z tonami)
- **Przyciski presetów** w ustawieniach limitera - zawsze wracają do stanu neutralnego po naciśnięciu
- **Poprawiono logikę `onLongPress`** - reset stanu na początku długiego naciśnięcia
- **Usunięto niepotrzebną funkcję** `_playStereoSound`

### Aktualizacja plików dźwiękowych:
- **Nowe formaty stereo** - lepsze wsparcie dla dźwięków dwukanałowych
- **Zaktualizowane nazwy plików** - bardziej opisowe i spójne

## [2024-12-19 15:30] - Implementacja logarytmicznej charakterystyki prędkości

### Zmiany w sterowaniu prędkością:
- **Nowa charakterystyka logarytmiczna** - zastąpienie liniowej charakterystyki na bardziej naturalną dla ludzkiej percepcji
- **25 kroków** w zakresie 400-4000ms z rozkładem logarytmicznym
- **Precyzyjna kontrola** przy niskich prędkościach (400-1000ms)
- **Szybki dostęp** do wysokich prędkości (1000-4000ms)

### Zmiany w interfejsie:
- **Wyświetlanie w sekundach** zamiast milisekund (z zaokrągleniem do 2 miejsc po przecinku)
- **Polskie tłumaczenie** "Prędkość" zamiast "Speed"
- **Angielskie tłumaczenie** "Speed" z sekundami zamiast milisekund

### Wartości w rozkładzie logarytmicznym:
400, 440, 485, 533, 587, 646, 711, 783, 862, 949, 1044, 1149, 1265, 1392, 1532, 1687, 1857, 2044, 2249, 2476, 2725, 3000, 3302, 3634, 4000 