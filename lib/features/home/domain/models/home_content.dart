import 'package:flutter/foundation.dart';
import 'package:modern_divination_hub/features/home/domain/models/article_item.dart';
import 'package:modern_divination_hub/features/home/domain/models/menu_feature.dart';

@immutable
class HomeContent {
  const HomeContent({
    required this.menuFeatures,
    required this.articles,
    required this.hasCompletedBaziProfile,
  });

  final List<MenuFeature> menuFeatures;
  final List<ArticleItem> articles;
  final bool hasCompletedBaziProfile;

  HomeContent copyWith({
    List<MenuFeature>? menuFeatures,
    List<ArticleItem>? articles,
    bool? hasCompletedBaziProfile,
  }) {
    return HomeContent(
      menuFeatures: menuFeatures ?? this.menuFeatures,
      articles: articles ?? this.articles,
      hasCompletedBaziProfile:
          hasCompletedBaziProfile ?? this.hasCompletedBaziProfile,
    );
  }
}