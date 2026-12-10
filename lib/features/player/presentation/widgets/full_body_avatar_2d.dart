import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../data/database/app_database.dart';

/// Full-body 2D layered avatar renderer for the Player screen (100 % offline).
class FullBodyAvatar2D extends StatelessWidget {
  const FullBodyAvatar2D({
    super.key,
    required this.layers,
    this.width = 160,
    this.height = 220,
  });

  final AvatarLayersConfig layers;
  final double width;
  final double height;

  Color _backgroundColor() => switch (layers.backgroundLayer) {
    'electric_glow' => AppColors.electricBlue.withValues(alpha: 0.22),
    'ember_glow' => AppColors.performanceOrange.withValues(alpha: 0.22),
    'victory_glow' => AppColors.victoryGreen.withValues(alpha: 0.22),
    _ => AppColors.midnightNavy,
  };

  Color _outfitColor() => switch (layers.outfitLayer) {
    'outfit_sport' => AppColors.performanceOrange,
    'outfit_scholar' => AppColors.electricBlue,
    'outfit_prospect' => const Color(0xFF4F9CFF),
    'outfit_pro' => const Color(0xFF2878FF),
    'outfit_all_star' => const Color(0xFF32C98A),
    'outfit_superstar' => const Color(0xFFFF8A32),
    'outfit_legend' => const Color(0xFFFFC857),
    'outfit_zen' => AppColors.victoryGreen,
    _ => const Color(0xFF7B8FA8),
  };

  Color _skinTone() => switch (layers.baseLayer) {
    'body_02' => const Color(0xFFD6A278),
    'body_03' => const Color(0xFF8D5B3C),
    _ => const Color(0xFFF0C4A0),
  };

  @override
  Widget build(BuildContext context) {
    final motion = AppMotion.of(context);
    return AnimatedContainer(
      duration: motion.fast,
      curve: motion.curve,
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: _backgroundColor(),
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.outline, width: 1.5),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Legs / Boots
          Positioned(
            bottom: height * 0.08,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _leg(),
                SizedBox(width: width * 0.08),
                _leg(),
              ],
            ),
          ),
          // Torso / Outfit
          Positioned(
            top: height * 0.38,
            child: Container(
              width: width * 0.44,
              height: height * 0.30,
              decoration: BoxDecoration(
                color: _outfitColor(),
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          // Head
          Positioned(
            top: height * 0.14,
            child: Container(
              width: width * 0.30,
              height: width * 0.30,
              decoration: BoxDecoration(
                color: _skinTone(),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Hair
          if (layers.hairLayer != 'hair_buzz')
            Positioned(
              top: height * 0.12,
              child: Container(
                width: width * 0.33,
                height: switch (layers.hairLayer) {
                  'hair_long' => width * 0.22,
                  'hair_medium' => width * 0.16,
                  _ => width * 0.11,
                },
                decoration: BoxDecoration(
                  color: AppColors.midnightNavy,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(width * 0.17),
                    bottom: Radius.circular(width * 0.04),
                  ),
                ),
              ),
            ),
          // Accessory
          if (layers.accessoryLayer == 'glasses')
            Positioned(
              top: height * 0.23,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _lens(),
                  SizedBox(width: width * 0.03),
                  _lens(),
                ],
              ),
            ),
          if (layers.accessoryLayer == 'headband')
            Positioned(
              top: height * 0.18,
              child: Container(
                width: width * 0.32,
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.performanceOrange,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          if (layers.accessoryLayer == 'badge_pin')
            Positioned(
              top: height * 0.44,
              right: width * 0.32,
              child: Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: AppColors.victoryGreen,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _leg() => Container(
    width: width * 0.14,
    height: height * 0.28,
    decoration: BoxDecoration(
      color: AppColors.deepSlate,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: AppColors.outline),
    ),
  );

  Widget _lens() => Container(
    width: width * 0.10,
    height: width * 0.06,
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.iceWhite, width: 1.5),
      borderRadius: BorderRadius.circular(4),
    ),
  );
}
