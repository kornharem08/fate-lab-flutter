import 'package:flutter/material.dart';
import 'package:modern_divination_hub/features/home/data/services/home_content_service.dart';
import 'package:modern_divination_hub/features/home/domain/models/article_item.dart';
import 'package:modern_divination_hub/features/home/domain/models/bazi_profile.dart';
import 'package:modern_divination_hub/features/home/domain/models/home_content.dart';
import 'package:modern_divination_hub/features/home/domain/models/menu_feature.dart';
import 'package:modern_divination_hub/features/home/domain/models/place_suggestion.dart';

class HomeContentRepository {
  HomeContentRepository({required HomeContentService service}) : _service = service;

  final HomeContentService _service;
  HomeContent? _cachedContent;
  BaziProfile? _cachedBaziProfile;

  BaziProfile? get cachedBaziProfile => _cachedBaziProfile;

  Future<HomeContent> getHomeContent() async {
    if (_cachedContent != null) {
      return _cachedContent!;
    }

    final rawContent = await _service.fetchHomeContentRaw();
    final rawMenu = rawContent['menuFeatures']! as List<Object>;
    final rawArticles = rawContent['articles']! as List<Object>;
    final content = HomeContent(
      menuFeatures: rawMenu
        .cast<Map<String, Object>>()
          .map(_mapMenuFeature)
          .toList(growable: false),
      articles: rawArticles
        .cast<Map<String, Object>>()
          .map(_mapArticle)
          .toList(growable: false),
      hasCompletedBaziProfile:
        rawContent['hasCompletedBaziProfile']! as bool,
    );

    _cachedContent = content;
    return content;
  }

  Future<HomeContent> saveBaziProfile(BaziProfile profile) async {
    await _service.saveBaziProfileRaw({
      'birthDate': profile.birthDate.toIso8601String(),
      'birthTimeHour': profile.birthTime.hour,
      'birthTimeMinute': profile.birthTime.minute,
      'birthPlace': profile.birthPlace,
      'latitude': profile.latitude,
      'longitude': profile.longitude,
      'gender': profile.gender.name,
    });

    _cachedBaziProfile = profile;

    final content = await getHomeContent();
    final updated = content.copyWith(hasCompletedBaziProfile: true);
    _cachedContent = updated;
    return updated;
  }

  Future<List<PlaceSuggestion>> searchBirthPlaces(String query) async {
    final rawSuggestions = await _service.fetchPlaceSuggestionsRaw(query);
    return rawSuggestions
        .map(
          (raw) => PlaceSuggestion(
            description: raw['description']! as String,
            latitude: raw['latitude']! as double,
            longitude: raw['longitude']! as double,
          ),
        )
        .toList(growable: false);
  }

  MenuFeature _mapMenuFeature(Map<String, Object> raw) {
    return MenuFeature(
      type: _featureTypeFromName(raw['type']! as String),
      title: raw['title']! as String,
      subtitle: raw['subtitle']! as String,
      icon: _iconFromName(raw['icon']! as String),
      backgroundColor: Color(raw['backgroundColor']! as int),
      foregroundColor: Color(raw['foregroundColor']! as int),
      imagePath: raw['imagePath']! as String,
      isEmphasized: raw['isEmphasized']! as bool,
    );
  }

  ArticleItem _mapArticle(Map<String, Object> raw) {
    return ArticleItem(
      title: raw['title']! as String,
      relativeTime: raw['relativeTime']! as String,
      imagePath: raw['imagePath']! as String,
    );
  }

  IconData _iconFromName(String iconName) {
    switch (iconName) {
      case 'auto_awesome_rounded':
        return Icons.auto_awesome_rounded;
      case 'style_rounded':
        return Icons.style_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }

  HomeFeatureType _featureTypeFromName(String typeName) {
    switch (typeName) {
      case 'bazi':
        return HomeFeatureType.bazi;
      case 'tarot':
        return HomeFeatureType.tarot;
      default:
        return HomeFeatureType.tarot;
    }
  }
}