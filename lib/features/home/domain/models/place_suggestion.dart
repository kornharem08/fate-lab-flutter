import 'package:flutter/foundation.dart';

@immutable
class PlaceSuggestion {
  const PlaceSuggestion({
    required this.description,
    required this.latitude,
    required this.longitude,
  });

  final String description;
  final double latitude;
  final double longitude;
}