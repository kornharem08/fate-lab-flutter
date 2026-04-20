import 'package:flutter/material.dart';
import 'package:modern_divination_hub/app/theme/app_theme.dart';
import 'package:modern_divination_hub/features/home/domain/models/article_item.dart';
import 'package:modern_divination_hub/features/home/presentation/widgets/article_card.dart';

class CommunitySection extends StatelessWidget {
  const CommunitySection({
    super.key,
    required this.articles,
  });

  final List<ArticleItem> articles;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'กระทู้ล่าสุด',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const Text(
              'ดูทั้งหมด',
              style: TextStyle(
                fontFamily: 'Kanit',
                color: AppTheme.subtleTextColor,
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        for (var index = 0; index < articles.length; index++) ...[
          ArticleCard(article: articles[index]),
          if (index != articles.length - 1) const SizedBox(height: 16),
        ],
      ],
    );
  }
}