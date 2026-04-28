# Pomysły na synchronizację cykli EMDR

## Problem
Aplikacja Flutter nie liczy poprawnie cykli EMDR, ponieważ nie odbiera powiadomień z ESP32 o aktualnym stanie licznika.

## Rozwiązania do rozważenia

### 1. Synchronizacja przez dodatkowy sygnał START (ZALECANE)
**Opis:** Zamiast tworzyć nową komendę SYNC, aplikacja wysyła dodatkowy sygnał START co np. 10 cykli.

**Zalety:**
- Wykorzystuje istniejącą logikę ESP32
- Nie wymaga zmian w kodzie ESP32
- Naturalna i prosta synchronizacja
- Niezauważalna dla użytkownika
- Synchronizacja na początku cyklu zapewnia płynność

**Implementacja:**
- Aplikacja śledzi liczbę cykli lokalnie
- Co 10 cykli wysyła dodatkowy sygnał START
- ESP32 resetuje licznik i zaczyna od nowa
- Efekt jest niezauważalny dla użytkownika

### 2. Komenda SYNC
**Opis:** Nowa komenda SYNC wysyłana co jakiś czas do synchronizacji licznika.

**Wady:**
- Wymaga zmian w kodzie ESP32
- Dodatkowa logika do obsługi

### 3. Nasłuchiwanie powiadomień STATE
**Opis:** Aplikacja nasłuchuje powiadomień o stanie z ESP32.

**Status:** Już zaimplementowane, ale ESP32 nie wysyła odpowiednich powiadomień.

## Aktualny status
- Aplikacja ma już zaimplementowane nasłuchiwanie powiadomień Bluetooth
- ESP32 wysyła powiadomienia "Animacja zatrzymana", ale nie informacje o liczniku cykli
- Potrzebna jest synchronizacja licznika cykli

## Następne kroki
1. Zaimplementować synchronizację przez dodatkowy sygnał START
2. Przetestować na urządzeniu
3. Dostroić częstotliwość synchronizacji (co 10 cykli)

## Uwagi techniczne
- Synchronizacja powinna odbywać się na początku cyklu
- Częstotliwość synchronizacji powinna być konfigurowalna
- Należy zachować płynność animacji dla użytkownika 