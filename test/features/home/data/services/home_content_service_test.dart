import 'package:flutter_test/flutter_test.dart';
import 'package:modern_divination_hub/features/home/data/services/home_content_service.dart';

void main() {
  test('fetchHomeContentRaw returns menu features and articles', () async {
    final service = HomeContentService();

    final rawContent = await service.fetchHomeContentRaw();
    final menuFeatures = rawContent['menuFeatures']! as List<Object>;
    final articles = rawContent['articles']! as List<Object>;

    expect(rawContent['hasCompletedBaziProfile'], isFalse);
    expect(menuFeatures.length, 2);
    expect(articles.length, 3);
  });
}