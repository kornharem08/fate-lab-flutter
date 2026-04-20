import 'package:flutter/foundation.dart';
import 'package:modern_divination_hub/features/home/domain/models/home_content.dart';
import 'package:modern_divination_hub/features/home/domain/models/place_suggestion.dart';

@immutable
class HomeViewState {
  const HomeViewState({
    this.isLoading = false,
    this.content,
    this.errorMessage,
    this.isSearchingPlaces = false,
    this.placeSuggestions = const [],
    this.placeSearchError,
  });

  final bool isLoading;
  final HomeContent? content;
  final String? errorMessage;
  final bool isSearchingPlaces;
  final List<PlaceSuggestion> placeSuggestions;
  final String? placeSearchError;

  HomeViewState copyWith({
    bool? isLoading,
    HomeContent? content,
    Object? errorMessage = _sentinel,
    bool? isSearchingPlaces,
    List<PlaceSuggestion>? placeSuggestions,
    Object? placeSearchError = _sentinel,
  }) {
    return HomeViewState(
      isLoading: isLoading ?? this.isLoading,
      content: content ?? this.content,
      errorMessage: identical(errorMessage, _sentinel)
          ? this.errorMessage
          : errorMessage as String?,
      isSearchingPlaces: isSearchingPlaces ?? this.isSearchingPlaces,
      placeSuggestions: placeSuggestions ?? this.placeSuggestions,
      placeSearchError: identical(placeSearchError, _sentinel)
          ? this.placeSearchError
          : placeSearchError as String?,
    );
  }

  static const _sentinel = Object();
}