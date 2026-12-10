# MyJourneyApp — LifeHabits RPG

Application mobile et PWA de suivi d'habitudes et d'objectifs personnels gamifiée (esthétique sport performance, 100 % offline-first).

## Architecture et Mécaniques Clés

* **100 % Offline-First & RGPD** : stockage local via SQLite / IndexedDB (`Drift`), journal d'événements immuable (`events`) sans collecte de données personnelles ni appel réseau.
* **6 Attributs de Progression** : Vigueur (`VIG`), Nutrition (`NUT`), Récupération (`REC`), Savoir (`SAV`), Structure (`STR`), Sérénité (`SER`) convergeant vers une note globale (`OVR`) et 6 Tiers (`Rookie` à `Legend`).
* **Cercle d'Affinité & 5 Archétypes** : `Athlète`, `Étudiant`, `Entrepreneur`, `Fédérateur` et `Sage` avec coefficients d'affinité `100 % / 60 % / 40 %` appliqués uniquement à la progression des 50 badges (5 sphères de 10 badges).
* **Boucle Anti-Culpabilité** : aucune perte d'XP, de niveau ou de badge en cas de journée manquée ; plafond quotidien à 150 XP.

## Lancer le projet en local

```bash
# Installer les dépendances
flutter pub get

# Exécuter les tests unitaires du moteur RPG
flutter test

# Lancer sur appareil connecté ou navigateur
flutter run
