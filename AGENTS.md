# MyJourney — Instructions pour les agents

Application Flutter **100 % offline-first**, architecture Clean / feature-first
(voir [ARCHITECTURE.md](ARCHITECTURE.md)).

## Règles non négociables

Avant toute tâche, lire et appliquer **[.antigravity/rules.md](.antigravity/rules.md)**
(source de vérité, version détaillée). Résumé :

1. **100 % offline** : aucun appel réseau, aucun compte serveur, aucune
   dépendance réseau, jamais de permission `INTERNET` dans le manifest `main`.
2. **Zéro punition** : une journée manquée ne retire jamais d'XP, de niveau,
   d'OVR ni de badge (valeurs monotones croissantes).
3. **Archétype immuable** : fixé définitivement à la création de l'avatar.
4. **Journal `events`** : append-only, uniquement des IDs et métriques, jamais
   de texte libre saisi par l'utilisateur.
5. **Tests** : chaque règle métier est couverte par un test unitaire avant de
   passer à l'écran suivant.

En cas de conflit entre une demande et ces règles, s'arrêter et le signaler
au lieu d'implémenter.

## Conventions

- Thème et tokens : `lib/core/theme/app_theme.dart` (couleurs `AppColors`,
  grille 8 px `AppSpacing`, `AppTypography`, animations via `AppMotion.of`
  qui respecte `AppAccessibility.reduceAnimations`).
- Material s'importe via `package:material_ui/material_ui.dart`.
- Flutter SDK : `C:\src\flutter\bin` (ajouter aussi `C:\Windows\System32`
  au PATH de la session).
- Avant de terminer : `dart format lib test`, `flutter analyze`, `flutter test`.
