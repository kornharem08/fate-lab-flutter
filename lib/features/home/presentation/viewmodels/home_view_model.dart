import 'package:flutter/foundation.dart';
import 'package:modern_divination_hub/features/home/data/repositories/home_content_repository.dart';
import 'package:modern_divination_hub/features/home/domain/models/bazi_profile.dart';
import 'package:modern_divination_hub/features/home/domain/models/menu_feature.dart';
import 'package:modern_divination_hub/features/home/presentation/viewmodels/home_view_state.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({required HomeContentRepository repository})
      : _repository = repository;

  final HomeContentRepository _repository;

  HomeViewState _state = const HomeViewState(isLoading: true);
  int _searchRequestToken = 0;

  HomeViewState get state => _state;

  Future<void> load() async {
    _state = _state.copyWith(isLoading: true, errorMessage: null);
    notifyListeners();

    try {
      final content = await _repository.getHomeContent();
      _state = HomeViewState(isLoading: false, content: content);
    } catch (error) {
      _state = HomeViewState(
        isLoading: false,
        errorMessage: error.toString(),
      );
    }

    notifyListeners();
  }

  bool shouldShowFirstTimeBaziModal(MenuFeature feature) {
    final content = _state.content;
    if (content == null) {
      return false;
    }
    return feature.type == HomeFeatureType.bazi &&
        !content.hasCompletedBaziProfile;
  }

  Future<void> saveBaziProfile(BaziProfile profile) async {
    final updatedContent = await _repository.saveBaziProfile(profile);
    _state = _state.copyWith(
      content: updatedContent,
      errorMessage: null,
    );
    notifyListeners();
  }

  Future<void> searchBirthPlaces(String query) async {
    final normalizedQuery = query.trim();
    _searchRequestToken += 1;
    final requestToken = _searchRequestToken;

    if (normalizedQuery.isEmpty) {
      _state = _state.copyWith(
        isSearchingPlaces: false,
        placeSuggestions: const [],
        placeSearchError: null,
      );
      notifyListeners();
      return;
    }

    _state = _state.copyWith(
      isSearchingPlaces: true,
      placeSearchError: null,
    );
    notifyListeners();

    try {
      final suggestions = await _repository.searchBirthPlaces(normalizedQuery);
      if (requestToken != _searchRequestToken) {
        return;
      }
      _state = _state.copyWith(
        isSearchingPlaces: false,
        placeSuggestions: suggestions,
        placeSearchError: null,
      );
      notifyListeners();
    } catch (error) {
      if (requestToken != _searchRequestToken) {
        return;
      }
      _state = _state.copyWith(
        isSearchingPlaces: false,
        placeSuggestions: const [],
        placeSearchError: error.toString(),
      );
      notifyListeners();
    }
  }

  void clearPlaceSuggestions() {
    _searchRequestToken += 1;
    _state = _state.copyWith(
      isSearchingPlaces: false,
      placeSuggestions: const [],
      placeSearchError: null,
    );
    notifyListeners();
  }
}