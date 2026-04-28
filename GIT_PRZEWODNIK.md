# Przewodnik Git dla EMDR EVA

## 🎯 Podstawowe informacje

### Gdzie są zapisane wersje?
- **Lokalnie**: W folderze `.git` w Twoim projekcie (ukryty folder)
- **Historia**: Wszystkie wersje są w Twoim komputerze
- **Bezpieczeństwo**: Możesz zawsze wrócić do dowolnej zapisanej wersji

## 📝 Podstawowe komendy Git

### Sprawdzenie statusu
```bash
git status          # Co się zmieniło od ostatniego commita
git log             # Historia wszystkich wersji
git log --oneline   # Krótka historia (tylko hashe i opisy)
```

### Zapisywanie wersji
```bash
git add .           # Dodaj wszystkie zmiany
git commit -m "Opis zmian"  # Zapisz wersję z opisem
```

### Cofanie zmian
```bash
git checkout .      # Cofnij wszystkie zmiany do ostatniego commita
git checkout [hash] # Wróć do konkretnej wersji
```

## 🔄 Procedura przed wyłączeniem komputera

### 1. Sprawdź co się zmieniło
```bash
git status
```

### 2. Jeśli masz stabilne zmiany - zapisz je
```bash
git add .
git commit -m "Opis tego co zrobiłeś"
```

### 3. Zapisz notatki o tym co robisz
- W jakim pliku pracujesz
- Jaką funkcję dodajesz
- Co było ostatnią zmianą

## 🔄 Procedura po włączeniu komputera

### 1. Sprawdź status projektu
```bash
git status
git log --oneline
```

### 2. Powiedz asystentowi:
```
"Kontynuuję pracę nad projektem EMDR EVA.
Ostatnio [opis tego co robiłeś].
Teraz chcę [nowa funkcja/zmiana]."
```

## 📋 Przykłady komunikatów commitów

### Dobre opisy:
- `"Dodano ikonę zegara z przekreśleniem gdy limiter wyłączony"`
- `"Naprawiono błąd kompilacji w limiter_settings_screen"`
- `"Dodano nowe presety cykli (6, 24, 36, 42)"`
- `"Zmieniono kolory ikon Bluetooth"`

### Złe opisy:
- `"zmiany"`
- `"fix"`
- `"update"`

## 🚨 Sytuacje awaryjne

### Jeśli coś się zepsuło:
```bash
git checkout .      # Cofnij wszystkie zmiany
```

### Jeśli chcesz wrócić do konkretnej wersji:
```bash
git log --oneline   # Znajdź hash wersji
git checkout [hash] # Wróć do tej wersji
```

### Jeśli chcesz zobaczyć co się zmieniło:
```bash
git diff            # Pokaż różnice w kodzie
```

## 💡 Wskazówki

### Kiedy zapisywać wersję?
- ✅ Po dodaniu nowej funkcji
- ✅ Po naprawieniu błędu
- ✅ Po większych zmianach w UI
- ✅ Przed eksperymentowaniem

### Jak często zapisywać?
- **Małe zmiany**: Co kilka minut pracy
- **Duże zmiany**: Po każdej ukończonej funkcji
- **Eksperymenty**: Przed i po eksperymencie

## 🔍 Przydatne skróty

### Sprawdź ostatnie zmiany:
```bash
git log -5 --oneline  # Ostatnie 5 wersji
```

### Zobacz co się zmieniło w konkretnym pliku:
```bash
git diff lib/screens/home_screen.dart
```

### Sprawdź historię konkretnego pliku:
```bash
git log --follow lib/screens/home_screen.dart
```

## 📞 Kontakt z asystentem

### Po przerwie w pracy:
```
"Witaj! Kontynuuję pracę nad EMDR EVA.
Ostatnio [opis ostatnich zmian].
Teraz chcę [nowa funkcja]."
```

### Jeśli coś nie działa:
```
"Pomocy! Mam problem z [opis problemu].
Ostatnia stabilna wersja to [opis].
Czy możesz pomóc?"
```

---

**Pamiętaj**: Git to Twój przyjaciel! Zawsze możesz wrócić do bezpiecznej wersji. 🛡️ 