import 'dart:convert';

class AppState {
  bool limiterActive;
  bool setsMode;
  int cyclesLimit;
  int minutesLimit;
  int secondsLimit;
  int speedStep;
  int intensity;
  int activationTime;
  String pulsationType;
  String ledMode;
  bool lampEnabled;
  int lampBrightness;
  String lampMode;
  int lampWidth;
  bool pulsatorsEnabled;

  AppState({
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
    required this.lampEnabled,
    required this.lampBrightness,
    required this.lampMode,
    required this.lampWidth,
    required this.pulsatorsEnabled,
  });

  factory AppState.fromJson(Map<String, dynamic> json) => AppState(
    limiterActive: json['limiterActive'] ?? false,
    setsMode: json['setsMode'] ?? false,
    cyclesLimit: json['cyclesLimit'] ?? 0,
    minutesLimit: json['minutesLimit'] ?? 0,
    secondsLimit: json['secondsLimit'] ?? 0,
    speedStep: json['speedStep'] ?? 10,
    intensity: json['intensity'] ?? 30,
    activationTime: json['activationTime'] ?? 100,
    pulsationType: json['pulsationType'] ?? 'S',
    ledMode: json['ledMode'] ?? 'SYNC',
    lampEnabled: json['lampEnabled'] ?? true,
    lampBrightness: json['lampBrightness'] ?? 50,
    lampMode: json['lampMode'] ?? 'NORMAL',
    lampWidth: json['lampWidth'] ?? 14,
    pulsatorsEnabled: json['pulsatorsEnabled'] ?? true,
  );

  Map<String, dynamic> toJson() => {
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
    'lampWidth': lampWidth,
    'pulsatorsEnabled': pulsatorsEnabled,
  };

  String toRawJson() => jsonEncode(toJson());
  factory AppState.fromRawJson(String str) => AppState.fromJson(jsonDecode(str));
} 