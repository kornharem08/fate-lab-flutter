import 'package:flutter/foundation.dart';

@immutable
class ArticleItem {
  const ArticleItem({
    required this.title,
    required this.relativeTime,
    required this.imagePath,
  });

  final String title;
  final String relativeTime;
  final String imagePath;
}