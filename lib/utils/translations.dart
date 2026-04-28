class Translations {
  static const Map<String, Map<String, String>> _translations = {
    'pl': {
      // Główne napisy
      'app_title': 'EMDR EVA',
      'ok': 'OK',
      'close': 'Zamknij',
      'cancel': 'Anuluj',
      'save': 'Zapisz',
      'reset': 'Reset',
      'status': 'Status',
      
      // Przyciski
      'start': 'START',
      'stop': 'STOP',
      'connect': 'Połącz',
      'disconnect': 'Rozłącz',
      'connecting': 'Łączenie...',
      
      // Limiter
      'limiter': 'LIMITER',
      'limiter_active': 'Limiter aktywny',
      'time': 'Czas',
      'cycles': 'Cykle',
      'minutes': 'min',
      'seconds': 's',
      'value_saved': 'Zapisano wartość {value} do preset {preset}',
      
      // Pulsator
      'pulsator_settings': 'USTAWIENIA PULSATORA',
      'pulsators_enabled': 'Pulsatory włączone',
      'intensity': 'Intensywność',
      'intensity_label': 'Intensywność',
      'activation_time': 'Czas aktywacji',
      'activation_time_label': 'Długość impulsu',
      'pulsation_type': 'Typ pulsacji',
      'pulsation_type_label': 'Typ pulsacji',
      'pulsation_type_s': 'S',
      'pulsation_type_xl': 'XL',
      'intensity_param': 'INT: {value}%',
      'activation_param': 'ACT: {value} ms',
      'type_param': 'TYPE: {value}',
      
      // Lampa
      'lamp_settings': 'USTAWIENIA LAMPY',
      
      // Słuchawki
      'headphones_settings': 'USTAWIENIA SŁUCHAWEK',
      'headphones_enabled': 'Słuchawki włączone',
      'volume': 'Głośność',
      'sound_type': 'Typ dźwięku',
      'user_sound': 'Własny dźwięk',
      'select_file': 'Wybierz plik',
      'no_file_selected': 'Nie wybrano pliku',
      
      // BLE
      'ble_connection': 'Połączenie BLE',
      'device_status': 'Status urządzenia',
      'initializing': 'Inicjalizacja...',
      'connected': 'Połączony',
      'disconnected': 'Rozłączony',
      'searching': 'Szukam urządzeń...',
      'no_devices': 'Nie znaleziono urządzeń',
      'ble_auto_connect_hint': 'Aplikacja automatycznie łączy się z urządzeniem ESP32',
      
      // Nowe statusy BLE dla uproszczonego overlay'a
      'searching_devices': 'Wyszukiwanie urządzeń...',
      'device_found': 'Znaleziono urządzenie',
      'ble_connecting': 'Łączenie...',
      'check_device_powered': 'Sprawdź czy urządzenie włączone',
      'device_not_found': 'Nie znaleziono urządzenia, sprawdź czy jest włączone',
      'ble_overlay_note': 'Aplikacja automatycznie łączy się z kontrolerem EMDR BOX',
      
      // Sterowanie
      'speed': 'Prędkość: {current} / {total} ({period} s)',
      'cycles_sent': 'Wysłano: {sent} / {total} cykli',
      'left': 'Lewo',
      'center': 'Środek',
      'right': 'Prawo',
      'led': 'LED',
      'led_enabled': 'Włączony',
      'led_disabled': 'Wyłączony',
      
      // Presety
      'preset': 'Preset',
      'load_preset': 'Załaduj preset',
      'save_preset': 'Zapisz preset',
      'preset_loaded': 'Preset załadowany',
      'preset_saved': 'Preset zapisany',
      'reset_presets': 'Reset presetów',
      'reset_presets_confirm': 'Czy na pewno chcesz przywrócić domyślne ustawienia wszystkich presetów?\n\nTa operacja usunie wszystkie zapisane przez Ciebie ustawienia i przywróci fabryczne wartości.',
      'reset_presets_success': 'Presety zostały zresetowane do domyślnych ustawień',
      'reset_presets_error': 'Błąd podczas resetowania presetów',
      'presets': 'Presety',
      'presets_management': 'Zarządzanie zapisanymi ustawieniami sesji',
      'reset_to_defaults': 'Resetuj do domyślnych',
      
      // Ustawienia
      'settings': 'Ustawienia',
      'language': 'Język',
      'language_selected': 'Wybrano język polski',
      'language_polish': 'Polski',
      'language_english': 'English',
      'select_language': 'Wybierz język',
      'app_info': 'Informacje o aplikacji',
      'app_version': 'Wersja aplikacji',
      'app_name': 'Nazwa aplikacji',
      'platform': 'System operacyjny',
      'language_section_title': 'Wybór języka',
      'app_info_section_title': 'Informacje o aplikacji',
      'app_name_label': 'Nazwa aplikacji',
      'app_version_label': 'Wersja aplikacji',
      'platform_label': 'Platforma',
      'website_label': 'Strona internetowa',
      
      // Kontakt
      'contact': 'Kontakt',
      'contact_section_title': 'Kontakt',
      'contact_phone': 'Telefon',
      'contact_email': 'E-mail',
      'contact_website': 'Strona internetowa',
      
      // Komunikaty
      'error': 'Błąd',
      'success': 'Sukces',
      'warning': 'Ostrzeżenie',
      'info': 'Informacja',
      'loading': 'Ładowanie...',
      'please_wait': 'Proszę czekać...',
      'phone_call_error': 'Nie można uruchomić telefonu: {phone}',
      'email_error': 'Nie można wysłać emaila do: {email}',
      'website_error': 'Nie można otworzyć strony internetowej: {url}',
      
      // Lepsze komunikaty błędów
      'phone_call_error_title': 'Błąd dzwonienia',
      'phone_call_error_message': 'Nie można zadzwonić na numer: {phone}',
      'phone_call_error_suggestions': 'Możliwe przyczyny:\n• Brak aplikacji telefonu\n• Brak uprawnień do dzwonienia\n• Testujesz na emulatorze',
      'email_error_title': 'Błąd wysyłania emaila',
      'email_error_message': 'Nie można wysłać emaila do: {email}',
      'email_error_suggestions': 'Możliwe przyczyny:\n• Brak aplikacji mail (Gmail, Outlook)\n• Nie skonfigurowane konto email\n• Brak uprawnień do maila',
      'website_error_title': 'Błąd otwierania strony',
      'website_error_message': 'Nie można otworzyć strony: {url}',
      'website_error_suggestions': 'Możliwe przyczyny:\n• Brak połączenia z internetem\n• Strona jest niedostępna\n• Brak przeglądarki',
      
      // Opcje pomocnicze
      'copy_phone': 'Skopiuj numer',
      'copy_email': 'Skopiuj email',
      'copy_url': 'Skopiuj adres',
      'open_browser': 'Otwórz przeglądarkę',
      'copied_to_clipboard': 'Skopiowano {item} do schowka',

      // Haptic
      'haptic_on': 'Haptyka włączona',
      'haptic_off': 'Haptyka wyłączona',
      'haptic_overlay': 'Włączono wibracje klawiszy',
      
      // App Reset
      'app_reset': 'Reset aplikacji',
      'app_reset_title': 'Reset aplikacji',
      'app_reset_message': 'Czy na pewno chcesz przywrócić domyślne ustawienia wszystkich presetów?\nTa operacja usunie wszystkie zapisane przez Ciebie ustawienia i przywróci wartości domyślne.',
      'restore_factory_settings': 'Przywróć ustawienia domyślne',
      'power_off_title': 'Wyłącz kontroler',
      'power_off_message': 'Czy na pewno chcesz wyłączyć kontroler i aplikację?',
    },
    'en': {
      // Main texts
      'app_title': 'EMDR EVA',
      'ok': 'OK',
      'close': 'Close',
      'cancel': 'Cancel',
      'save': 'Save',
      'reset': 'Reset',
      'status': 'Status',
      
      // Buttons
      'start': 'START',
      'stop': 'STOP',
      'connect': 'Connect',
      'disconnect': 'Disconnect',
      'connecting': 'Connecting...',
      
      // Limiter
      'limiter': 'LIMITER',
      'limiter_active': 'Limiter active',
      'time': 'Time',
      'cycles': 'Cycles',
      'minutes': 'min',
      'seconds': 's',
      'value_saved': 'Saved value {value} to preset {preset}',
      
      // Pulsator
      'pulsator_settings': 'PULSATOR SETTINGS',
      'pulsators_enabled': 'Pulsators enabled',
      'intensity': 'Intensity',
      'intensity_label': 'INTENSITY (INT)',
      'activation_time': 'Activation time',
      'activation_time_label': 'ACTIVATION TIME (ACT)',
      'pulsation_type': 'Pulsation type',
      'pulsation_type_label': 'PULSATION TYPE (TYPE)',
      'pulsation_type_s': 'S',
      'pulsation_type_xl': 'XL',
      'intensity_param': 'INT: {value}%',
      'activation_param': 'ACT: {value} ms',
      'type_param': 'TYPE: {value}',
      
      // Lamp
      'lamp_settings': 'LAMP SETTINGS',
      
      // Headphones
      'headphones_settings': 'HEADPHONES SETTINGS',
      'headphones_enabled': 'Headphones enabled',
      'volume': 'Volume',
      'sound_type': 'Sound type',
      'user_sound': 'Custom sound',
      'select_file': 'Select file',
      'no_file_selected': 'No file selected',
      
      // BLE
      'ble_connection': 'BLE Connection',
      'device_status': 'Device status',
      'initializing': 'Initializing...',
      'connected': 'Connected',
      'disconnected': 'Disconnected',
      'searching': 'Searching devices...',
      'no_devices': 'No devices found',
      'ble_auto_connect_hint': 'The application automatically connects to the ESP32 device',
      
      // Nowe statusy BLE dla uproszczonego overlay'a
      'searching_devices': 'Searching devices...',
      'device_found': 'Device found',
      'ble_connecting': 'Connecting...',
      'check_device_powered': 'Check if device is powered on',
      'device_not_found': 'Device not found, please check if it is powered on',
      'ble_overlay_note': 'The application automatically connects to the EMDR BOX controller',
      
      // Control
      'speed': 'Speed: {current} / {total} ({period} s)',
      'cycles_sent': 'Sent: {sent} / {total} cycles',
      'left': 'Left',
      'center': 'Center',
      'right': 'Right',
      'led': 'LED',
      'led_enabled': 'Enabled',
      'led_disabled': 'Disabled',
      
      // Presets
      'preset': 'Preset',
      'load_preset': 'Load preset',
      'save_preset': 'Save preset',
      'preset_loaded': 'Preset loaded',
      'preset_saved': 'Preset saved',
      'reset_presets': 'Reset presets',
      'reset_presets_confirm': 'Are you sure you want to restore default settings for all presets?\n\nThis operation will remove all your saved settings and restore factory values.',
      'reset_presets_success': 'Presets have been reset to default settings',
      'reset_presets_error': 'Error while resetting presets',
      'presets': 'Presets',
      'presets_management': 'Management of saved session settings',
      'reset_to_defaults': 'Reset to defaults',
      
      // Settings
      'settings': 'Settings',
      'language': 'Language',
      'language_selected': 'You have selected English',
      'language_polish': 'Polski',
      'language_english': 'English',
      'select_language': 'Select language',
      'app_info': 'Application Info',
      'app_version': 'Application Version',
      'app_name': 'Application Name',
      'platform': 'Platform',
      'language_section_title': 'Language selection',
      'app_info_section_title': 'App Information',
      'app_name_label': 'App Name',
      'app_version_label': 'App Version',
      'platform_label': 'Platform',
      'website_label': 'Website',
      
      // Kontakt
      'contact': 'Contact',
      'contact_section_title': 'Contact',
      'contact_phone': 'Phone',
      'contact_email': 'Email',
      'contact_website': 'Website',
      
      // Messages
      'error': 'Error',
      'success': 'Success',
      'warning': 'Warning',
      'info': 'Information',
      'loading': 'Loading...',
      'please_wait': 'Please wait...',
      'phone_call_error': 'Cannot make phone call to: {phone}',
      'email_error': 'Cannot send email to: {email}',
      'website_error': 'Cannot open website: {url}',
      
      // Lepsze komunikaty błędów
      'phone_call_error_title': 'Phone Call Error',
      'phone_call_error_message': 'Cannot call number: {phone}',
      'phone_call_error_suggestions': 'Possible causes:\n• No phone app installed\n• No permission to make calls\n• Testing on emulator',
      'email_error_title': 'Email Error',
      'email_error_message': 'Cannot send email to: {email}',
      'email_error_suggestions': 'Possible causes:\n• No email app (Gmail, Outlook)\n• No email account configured\n• No permission to send emails',
      'website_error_title': 'Website Error',
      'website_error_message': 'Cannot open website: {url}',
      'website_error_suggestions': 'Possible causes:\n• No internet connection\n• Website is unavailable\n• No browser installed',
      
      // Opcje pomocnicze
      'copy_phone': 'Copy number',
      'copy_email': 'Copy email',
      'copy_url': 'Copy URL',
      'open_browser': 'Open browser',
      'copied_to_clipboard': 'Copied {item} to clipboard',

      // Haptic
      'haptic_on': 'Key vibration enabled',
      'haptic_off': 'Key vibration disabled',
      'haptic_overlay': 'Key vibration enabled',
      
      // App Reset
      'app_reset': 'App reset',
      'app_reset_title': 'App reset',
      'app_reset_message': 'Are you sure you want to restore default settings for all presets?\nThis action will delete all your saved settings and restore default values.',
      'restore_factory_settings': 'Restore default settings',
      'power_off_title': 'Power off',
      'power_off_message': 'Are you sure you want to turn off the controller and the app?',
    },
    'de': {
      'app_title': 'EMDR EVA',
      'language_selected': 'Sie haben Deutsch gewählt',
      'haptic_on': 'Tastenvibration aktiviert',
      'haptic_off': 'Tastenvibration deaktiviert',
      'haptic_overlay': 'Tastenvibration aktiviert',
      'app_reset': 'App-Zurücksetzung',
      'app_reset_title': 'App-Zurücksetzung',
      'app_reset_message': 'Möchten Sie wirklich die Standardeinstellungen aller Presets wiederherstellen?\nDieser Vorgang löscht alle Ihre gespeicherten Einstellungen und stellt die Standardwerte wieder her.',
      'restore_factory_settings': 'Standardeinstellungen wiederherstellen',
      'language_section_title': 'Sprachauswahl',
      'app_info_section_title': 'App-Informationen',
      'app_name': 'App-Name',
      'app_version': 'App-Version',
      'platform': 'Plattform',
      'website': 'Webseite',
      'contact_section_title': 'Kontakt',
      'contact_phone': 'Telefon',
      'contact_email': 'E-Mail',
      'contact_website': 'Webseite',
      'power_off_title': 'Controller ausschalten',
      'power_off_message': 'Möchten Sie den Controller wirklich ausschalten?',
    },
    'cs': {
      'app_title': 'EMDR EVA',
      'language_selected': 'Zvolili jste češtinu',
      'haptic_on': 'Vibrace kláves byla zapnuta',
      'haptic_off': 'Vibrace kláves byla vypnuta',
      'haptic_overlay': 'Vibrace kláves byla zapnuta',
      'app_reset': 'Obnovení aplikace',
      'app_reset_title': 'Obnovení aplikace',
      'app_reset_message': 'Opravdu chcete obnovit výchozí nastavení všech předvoleb?\nTato operace smaže všechna Vaše uložená nastavení a obnoví výchozí hodnoty.',
      'restore_factory_settings': 'Obnovit výchozí nastavení',
      'language_section_title': 'Výběr jazyka',
      'app_info_section_title': 'Informace o aplikaci',
      'app_name': 'Název aplikace',
      'app_version': 'Verze aplikace',
      'platform': 'Platforma',
      'website': 'Webová stránka',
      'contact_section_title': 'Kontakt',
      'contact_phone': 'Telefon',
      'contact_email': 'E-mail',
      'contact_website': 'Webová stránka',
      'power_off_title': 'Vypnout kontroler',
      'power_off_message': 'Opravdu chcete vypnout kontroler a aplikaci?',
    },
    'fr': {
      'app_title': 'EMDR EVA',
      'language_selected': 'Vous avez sélectionné le français',
      'haptic_on': 'Vibration des touches activée',
      'haptic_off': 'Vibration des touches désactivée',
      'haptic_overlay': 'Vibration des touches activée',
      'app_reset': 'Réinitialisation de l\'application',
      'app_reset_title': 'Réinitialisation de l\'application',
      'app_reset_message': 'Voulez-vous vraiment restaurer les paramètres par défaut de tous les préréglages ?\nCette opération supprimera tous vos réglages enregistrés et rétablira les valeurs par défaut.',
      'restore_factory_settings': 'Restaurer les paramètres par défaut',
      'language_section_title': 'Sélection de la langue',
      'app_info_section_title': 'Informations sur l’application',
      'app_name': 'Nom de l’application',
      'app_version': 'Version de l’application',
      'platform': 'Plateforme',
      'website': 'Site web',
      'contact_section_title': 'Contact',
      'contact_phone': 'Téléphone',
      'contact_email': 'E-mail',
      'contact_website': 'Site web',
      'power_off_title': 'Éteindre le contrôleur',
      'power_off_message': 'Voulez-vous vraiment éteindre le contrôleur et l’application ?',
    },
    'it': {
      'app_title': 'EMDR EVA',
      'language_selected': 'Hai selezionato l\'italiano',
      'haptic_on': 'Vibrazione dei tasti attivata',
      'haptic_off': 'Vibrazione dei tasti disattivata',
      'haptic_overlay': 'Vibrazione dei tasti attivata',
      'app_reset': 'Ripristino dell\'app',
      'app_reset_title': 'Ripristino dell\'app',
      'app_reset_message': 'Sei sicuro di voler ripristinare le impostazioni predefinite di tutti i preset?\nQuesta operazione eliminerà tutte le impostazioni salvate e ripristinerà i valori predefiniti.',
      'restore_factory_settings': 'Ripristina le impostazioni predefinite',
      'language_section_title': 'Selezione della lingua',
      'app_info_section_title': 'Informazioni sull’app',
      'app_name': 'Nome dell’app',
      'app_version': 'Versione dell’app',
      'platform': 'Piattaforma',
      'website': 'Sito web',
      'contact_section_title': 'Contatto',
      'contact_phone': 'Telefono',
      'contact_email': 'Email',
      'contact_website': 'Sito web',
      'power_off_title': 'Spegni il controller',
      'power_off_message': 'Sei sicuro di voler spegnere il controller e l’app?',
    },
  };

  static String _currentLanguage = 'pl';

  static void setLanguage(String language) {
    if (_translations.containsKey(language)) {
      _currentLanguage = language;
    }
  }

  static String get currentLanguage => _currentLanguage;

  static String tr(String key, [Map<String, String>? params]) {
    final translation = _translations[_currentLanguage]?[key] ?? key;
    
    if (params != null) {
      String result = translation;
      params.forEach((param, value) {
        result = result.replaceAll('{$param}', value);
      });
      return result;
    }
    
    return translation;
  }

  static List<String> get availableLanguages => _translations.keys.toList();
  
  static String getLanguageName(String languageCode) {
    switch (languageCode) {
      case 'pl':
        return 'Polski';
      case 'en':
        return 'English';
      case 'de':
        return 'Deutsch';
      case 'cs':
        return 'Čeština';
      case 'fr':
        return 'Français';
      case 'it':
        return 'Italiano';
      default:
        return languageCode;
    }
  }
} 