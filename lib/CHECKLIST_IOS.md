# Checklist: Flutter → iOS na Macu

## 1. Przygotowanie środowiska
- [ ] Zainstaluj **Xcode** z Mac App Store.
- [ ] Otwórz Xcode i zaakceptuj licencję (uruchom Xcode raz po instalacji).
- [ ] Zainstaluj **CocoaPods** (w terminalu: `sudo gem install cocoapods` lub `brew install cocoapods`).
- [ ] Zainstaluj **Flutter SDK** (jeśli nie masz).
- [ ] (Opcjonalnie) Zainstaluj edytor kodu: VS Code, Android Studio, IntelliJ, itp.

## 2. Przygotowanie projektu
- [ ] Skopiuj cały folder projektu na Maca (np. przez pendrive, chmurę, git).
- [ ] Otwórz terminal w katalogu projektu.
- [ ] Wykonaj `flutter pub get` (pobranie zależności).
- [ ] Przejdź do katalogu `ios` i uruchom `pod install`.
- [ ] (Opcjonalnie) Wykonaj `flutter clean` przed powyższymi krokami.

## 3. Konfiguracja i testy
- [ ] Uruchom `flutter doctor` i upewnij się, że nie ma krytycznych błędów (szczególnie sekcja [✓] Xcode).
- [ ] Uruchom aplikację na symulatorze iOS:  
  `flutter run` lub przez Xcode (otwórz `ios/Runner.xcworkspace`).
- [ ] Przetestuj aplikację na symulatorze i na fizycznym urządzeniu (wymaga konta Apple Developer).

## 4. Dostosowanie projektu iOS
- [ ] Otwórz `ios/Runner.xcworkspace` w Xcode.
- [ ] Ustaw **Bundle Identifier** (unikalny identyfikator aplikacji).
- [ ] Ustaw wersję i numer builda.
- [ ] Dodaj ikony aplikacji i splash screen (jeśli nie masz).
- [ ] Dodaj wymagane uprawnienia do `Info.plist` (np. Bluetooth, kamera, lokalizacja).
- [ ] Uzupełnij opisy uprawnień (Privacy - ... Usage Description).
- [ ] Sprawdź, czy wszystkie pluginy działają na iOS (np. BLE, audio, powiadomienia).

## 5. Testy i debugowanie
- [ ] Przetestuj całą funkcjonalność na symulatorze i urządzeniu.
- [ ] Sprawdź tłumaczenia, UI, responsywność, uprawnienia.
- [ ] Popraw ewentualne błędy specyficzne dla iOS.

## 6. Przygotowanie do publikacji
- [ ] Zarejestruj aplikację w App Store Connect (https://appstoreconnect.apple.com).
- [ ] Uzupełnij metadane, zrzuty ekranu, politykę prywatności.
- [ ] Zbuduj archiwum w Xcode (Product > Archive).
- [ ] Prześlij aplikację do App Store Connect (Xcode Organizer).
- [ ] Prześlij do recenzji.

---

**Wskazówki:**
- Jeśli pojawią się błędy CocoaPods, uruchom `pod repo update` lub `pod install` ponownie.
- Jeśli aplikacja nie uruchamia się na urządzeniu, sprawdź provisioning profile i certyfikaty w Xcode.
- Do testów na fizycznym urządzeniu wymagane jest konto Apple Developer (płatne). 