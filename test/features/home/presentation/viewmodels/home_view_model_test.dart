import 'package:flutter_test/flutter_test.dart';
import 'package:modern_divination_hub/features/home/data/repositories/home_content_repository.dart';
import 'package:modern_divination_hub/features/home/data/services/home_content_service.dart';
import 'package:modern_divination_hub/features/home/domain/models/bazi_profile.dart';
import 'package:modern_divination_hub/features/home/presentation/viewmodels/home_view_model.dart';

void main() {
  test('load populates immutable state from repository', () async {
    final repository = HomeContentRepository(service: HomeContentService());
    final viewModel = HomeViewModel(repository: repository);

    expect(viewModel.state.isLoading, isTrue);
    expect(viewModel.state.content, isNull);

    await viewModel.load();

    expect(viewModel.state.isLoading, isFalse);
    expect(viewModel.state.errorMessage, isNull);
    expect(viewModel.state.content, isNotNull);
    expect(viewModel.state.content!.articles.length, 3);
    expect(viewModel.state.content!.hasCompletedBaziProfile, isFalse);

    await viewModel.saveBaziProfile(
      BaziProfile(
        birthDate: DateTime(1995, 6, 1),
        birthTime: const TimeOfDayValue(hour: 9, minute: 30),
        birthPlace: 'Bangkok',
        latitude: 13.7563,
        longitude: 100.5018,
        gender: BaziGender.unspecified,
      ),
    );

    expect(viewModel.state.content!.hasCompletedBaziProfile, isTrue);
  });
}