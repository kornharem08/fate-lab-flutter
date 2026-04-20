import 'package:flutter_test/flutter_test.dart';
import 'package:modern_divination_hub/features/home/data/repositories/home_content_repository.dart';
import 'package:modern_divination_hub/features/home/data/services/home_content_service.dart';

void main() {
  test('getHomeContent maps and caches the service response', () async {
    final service = _FakeHomeContentService();
    final repository = HomeContentRepository(service: service);

    final first = await repository.getHomeContent();
    final second = await repository.getHomeContent();

    expect(service.callCount, 1);
    expect(identical(first, second), isTrue);
    expect(first.menuFeatures.first.title, 'ดูดวง Bazi');
    expect(first.hasCompletedBaziProfile, isFalse);
    expect(first.articles.first.relativeTime, '2 HOURS AGO');
  });
}

class _FakeHomeContentService extends HomeContentService {
  int callCount = 0;

  @override
  Future<Map<String, Object>> fetchHomeContentRaw() async {
    callCount += 1;
    return super.fetchHomeContentRaw();
  }
}