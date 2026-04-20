import 'package:flutter/material.dart';
import 'package:modern_divination_hub/features/home/domain/models/menu_feature.dart';

class MenuCard extends StatelessWidget {
  const MenuCard({
    super.key,
    required this.card,
    this.onTap,
  });

  final MenuFeature card;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final subtitleColor = card.foregroundColor.withValues(alpha: 0.62);
    final borderColor = card.isEmphasized
        ? Colors.transparent
        : const Color(0x1AC6C6C6);

    return AspectRatio(
      aspectRatio: 1,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: card.backgroundColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
              boxShadow: card.isEmphasized
                  ? null
                  : const [
                      BoxShadow(
                        color: Color(0x0A1A1C1C),
                        blurRadius: 32,
                        offset: Offset(0, 12),
                      ),
                    ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Opacity(
                    opacity: card.isEmphasized ? 0.1 : 0.06,
                    child: Image.asset(card.imagePath, fit: BoxFit.cover),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(card.icon, size: 52, color: card.foregroundColor),
                        const SizedBox(height: 14),
                        Text(
                          card.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Kanit',
                            color: card.foregroundColor,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          card.subtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'Kanit',
                            color: subtitleColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w300,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}