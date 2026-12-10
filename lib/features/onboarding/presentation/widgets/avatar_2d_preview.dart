import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../data/database/app_database.dart';

/// Predefined 2D avatar layer presets (100 % offline, stable IDs).
abstract final class AvatarLayerPresets {
  static const List<(String id, String label)> bases = [
    ('body_01', 'Silhouette A'),
    ('body_02', 'Silhouette B'),
    ('body_03', 'Silhouette C'),
  ];

  static const List<(String id, String label)> hairs = [
    ('hair_short', 'Courts'),
    ('hair_medium', 'Mi-longs'),
    ('hair_long', 'Longs'),
    ('hair_buzz', 'Rasés'),
  ];

  static const List<(String id, String label)> outfits = [
    ('outfit_sport', 'Sport'),
    ('outfit_scholar', 'Académique'),
    ('outfit_blazer', 'Stratège'),
    ('outfit_casual', 'Urbain'),
    ('outfit_zen', 'Serein'),
  ];

  static const List<(String id, String label)> accessories = [
    ('none', 'Aucun'),
    ('glasses', 'Lunettes'),
    ('headband', 'Bandeau'),
    ('badge_pin', 'Insigne'),
  ];

  static const List<(String id, String label)> backgrounds = [
    ('midnight_navy', 'Nuit'),
    ('electric_glow', 'Électrique'),
    ('ember_glow', 'Énergie'),
    ('victory_glow', 'Sérénité'),
  ];

  static const AvatarLayersConfig defaultConfig = AvatarLayersConfig(
    baseLayer: 'body_01',
    hairLayer: 'hair_short',
    outfitLayer: 'outfit_sport',
    accessoryLayer: 'none',
    auraLayer: 'none',
    backgroundLayer: 'midnight_navy',
  );
}

/// Offline 2D layered avatar renderer composed from [AvatarLayersConfig].
class Avatar2DPreview extends StatelessWidget {
  const Avatar2DPreview({super.key, required this.layers, this.size = 136});

  final AvatarLayersConfig layers;
  final double size;

  Color _backgroundColor() => switch (layers.backgroundLayer) {
    'electric_glow' => AppColors.electricBlue.withValues(alpha: 0.22),
    'ember_glow' => AppColors.performanceOrange.withValues(alpha: 0.22),
    'victory_glow' => AppColors.victoryGreen.withValues(alpha: 0.22),
    _ => AppColors.midnightNavy,
  };

  Color _outfitColor() => switch (layers.outfitLayer) {
    'outfit_sport' => AppColors.performanceOrange,
    'outfit_scholar' => AppColors.electricBlue,
    'outfit_blazer' => const Color(0xFF5B7CFA),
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
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _backgroundColor(),
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: AppColors.outline, width: 1.5),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Layer 1: Torso / Outfit
          Positioned(
            bottom: 0,
            child: Container(
              width: size * 0.64,
              height: size * 0.36,
              decoration: BoxDecoration(
                color: _outfitColor(),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(size * 0.24),
                ),
              ),
            ),
          ),
          // Layer 2: Head / Base
          Positioned(
            top: size * 0.20,
            child: Container(
              width: size * 0.38,
              height: size * 0.38,
              decoration: BoxDecoration(
                color: _skinTone(),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Layer 3: Hair
          if (layers.hairLayer != 'hair_buzz')
            Positioned(
              top: size * 0.16,
              child: Container(
                width: size * 0.42,
                height: switch (layers.hairLayer) {
                  'hair_long' => size * 0.26,
                  'hair_medium' => size * 0.20,
                  _ => size * 0.14,
                },
                decoration: BoxDecoration(
                  color: AppColors.midnightNavy,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(size * 0.21),
                    bottom: Radius.circular(size * 0.06),
                  ),
                ),
              ),
            ),
          // Layer 4: Accessory
          if (layers.accessoryLayer == 'glasses')
            Positioned(
              top: size * 0.35,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _lens(size),
                  SizedBox(width: size * 0.04),
                  _lens(size),
                ],
              ),
            ),
          if (layers.accessoryLayer == 'headband')
            Positioned(
              top: size * 0.25,
              child: Container(
                width: size * 0.40,
                height: size * 0.06,
                decoration: BoxDecoration(
                  color: AppColors.performanceOrange,
                  borderRadius: BorderRadius.circular(size * 0.03),
                ),
              ),
            ),
          if (layers.accessoryLayer == 'badge_pin')
            Positioned(
              bottom: size * 0.12,
              right: size * 0.26,
              child: Container(
                width: size * 0.11,
                height: size * 0.11,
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

  Widget _lens(double s) => Container(
    width: s * 0.12,
    height: s * 0.08,
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.iceWhite, width: 1.5),
      borderRadius: BorderRadius.circular(4),
    ),
  );
}
