// UWAGA: Model AppState (do zapisu stanu aplikacji) ma te same pola co Preset, poza name i lampColor.
class Preset {
  final String name;
  final bool limiterActive;
  final bool setsMode;
  final int cyclesLimit;
  final int minutesLimit;
  final int secondsLimit;
  final int speedStep;
  final int intensity;
  final int activationTime;
  final String pulsationType;
  final String ledMode;
  final bool? lampEnabled;
  final int? lampBrightness;
  final String? lampMode;
  final String? lampColor;
  final int? lampWidth;
  final bool? pulsatorsEnabled; // Dodajemy pole dla stanu pulsatorów
  final bool? headphonesEnabled; // Dodajemy pole dla stanu słuchawek
  final int? headphonesVolume; // Dodajemy pole dla głośności słuchawek
  final String? headphonesSoundType; // Dodajemy pole dla typu dźwięku słuchawek

  const Preset({
    required this.name,
    required this.limiterActive,
    required this.setsMode,
    required this.cyclesLimit,
    required this.minutesLimit,
    required this.secondsLimit,
    required this.speedStep,
    required this.intensity,
    required this.activationTime,
    required this.pulsationType,
    required this.ledMode,
    this.lampEnabled,
    this.lampBrightness,
    this.lampMode,
    this.lampColor,
    this.lampWidth,
    this.pulsatorsEnabled, // Dodajemy parametr
    this.headphonesEnabled, // Dodajemy parametr
    this.headphonesVolume, // Dodajemy parametr
    this.headphonesSoundType, // Dodajemy parametr
  });

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'limiterActive': limiterActive,
      'setsMode': setsMode,
      'cyclesLimit': cyclesLimit,
      'minutesLimit': minutesLimit,
      'secondsLimit': secondsLimit,
      'speedStep': speedStep,
      'intensity': intensity,
      'activationTime': activationTime,
      'pulsationType': pulsationType,
      'ledMode': ledMode,
      'lampEnabled': lampEnabled,
      'lampBrightness': lampBrightness,
      'lampMode': lampMode,
      'lampColor': lampColor,
      'lampWidth': lampWidth,
      'pulsatorsEnabled': pulsatorsEnabled, // Dodajemy do JSON
      'headphonesEnabled': headphonesEnabled, // Dodajemy do JSON
      'headphonesVolume': headphonesVolume, // Dodajemy do JSON
      'headphonesSoundType': headphonesSoundType, // Dodajemy do JSON
    };
  }

  // Create from JSON
  factory Preset.fromJson(Map<String, dynamic> json) {
    return Preset(
      name: json['name'] ?? 'Preset',
      limiterActive: json['limiterActive'] ?? true,
      setsMode: json['setsMode'] ?? true,
      cyclesLimit: json['cyclesLimit'] ?? 24,
      minutesLimit: json['minutesLimit'] ?? 1,
      secondsLimit: json['secondsLimit'] ?? 30,
      speedStep: json['speedStep'] ?? 10,
      intensity: json['intensity'] ?? 100,
      activationTime: json['activationTime'] ?? 100,
      pulsationType: json['pulsationType'] ?? 'S',
      ledMode: json['ledMode'] ?? 'SYNC',
      lampEnabled: json['lampEnabled'],
      lampBrightness: json['lampBrightness'],
      lampMode: json['lampMode'],
      lampColor: json['lampColor'],
      lampWidth: json['lampWidth'],
      pulsatorsEnabled: json['pulsatorsEnabled'], // Dodajemy z JSON
      headphonesEnabled: json['headphonesEnabled'], // Dodajemy z JSON
      headphonesVolume: json['headphonesVolume'], // Dodajemy z JSON
      headphonesSoundType: json['headphonesSoundType'], // Dodajemy z JSON
    );
  }

  // Create empty preset
  factory Preset.empty(int index) {
    return Preset(
      name: 'Preset ${index + 1}',
      limiterActive: true,
      setsMode: true,
      cyclesLimit: 24,
      minutesLimit: 1,
      secondsLimit: 30,
      speedStep: 10,
      intensity: 100,
      activationTime: 100,
      pulsationType: 'S',
      ledMode: 'SYNC',
      lampWidth: 14, // Domyślnie 100%
      pulsatorsEnabled: true, // Domyślnie włączone
      headphonesEnabled: true, // Domyślnie włączone
      headphonesVolume: 50, // Domyślnie 50%
      headphonesSoundType: 'click1', // Domyślny typ dźwięku
    );
  }


} 