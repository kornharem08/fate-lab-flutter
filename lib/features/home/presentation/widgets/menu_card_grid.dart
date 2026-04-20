import 'package:flutter/material.dart';
import 'package:modern_divination_hub/features/home/domain/models/menu_feature.dart';
import 'package:modern_divination_hub/features/home/presentation/widgets/menu_card.dart';

class MenuCardGrid extends StatelessWidget {
  const MenuCardGrid({
    super.key,
    required this.cards,
    required this.useSingleColumn,
    required this.onCardTap,
  });

  final List<MenuFeature> cards;
  final bool useSingleColumn;
  final ValueChanged<MenuFeature> onCardTap;

  @override
  Widget build(BuildContext context) {
    if (useSingleColumn) {
      return Column(
        children: [
          for (var index = 0; index < cards.length; index++) ...[
            MenuCard(
              card: cards[index],
              onTap: () => onCardTap(cards[index]),
            ),
            if (index != cards.length - 1) const SizedBox(height: 16),
          ],
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: MenuCard(
            card: cards[0],
            onTap: () => onCardTap(cards[0]),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: MenuCard(
            card: cards[1],
            onTap: () => onCardTap(cards[1]),
          ),
        ),
      ],
    );
  }
}