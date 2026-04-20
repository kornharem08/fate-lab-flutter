import 'package:flutter/foundation.dart';

enum BaziGender {
  male,
  female,
  unspecified,
}

@immutable
class BaziProfile {
  const BaziProfile({
    required this.birthDate,
    required this.birthTime,
    required this.birthPlace,
    required this.latitude,
    required this.longitude,
    required this.gender,
  });

  final DateTime birthDate;
  final TimeOfDayValue birthTime;
  final String birthPlace;
  final double latitude;
  final double longitude;
  final BaziGender gender;
}

@immutable
class TimeOfDayValue {
  const TimeOfDayValue({
    required this.hour,
    required this.minute,
  });

  final int hour;
  final int minute;
}