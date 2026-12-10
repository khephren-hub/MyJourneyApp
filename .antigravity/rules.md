# MyJourney — Règles non négociables

Ces règles s'appliquent à **tout le projet** (code, dépendances, tests, revues).
Aucune exception sans décision explicite et documentée du propriétaire du projet.

---

## 1. 100 % offline

- Aucun appel réseau, sous aucune forme : pas de HTTP/HTTPS, WebSocket, gRPC,
  Firebase, analytics, crash reporting distant, publicité, A/B testing,
  téléchargement de polices ou d'assets au runtime.
- Aucun compte serveur : pas d'inscription, de login, de synchronisation cloud
  ni d'identifiant utilisateur distant. Toutes les données restent sur l'appareil.
- La permission `android.permission.INTERNET` ne doit **jamais** apparaître
  dans `android/app/src/main/AndroidManifest.xml`. Le garde-fou
  `android/app/src/release/AndroidManifest.xml` (`tools:node="remove"`) ne doit
  pas être supprimé.
- Toute nouvelle dépendance doit être vérifiée : refusée si elle effectue des
  appels réseau ou ajoute la permission INTERNET (ex. `http`, `dio`,
  `google_fonts`, `firebase_*` sont interdits).
- Les polices et assets sont embarqués dans `assets/`.

## 2. Zéro mécanisme de punition

- Une journée manquée ne retire **jamais** d'XP, de niveau, d'OVR ni de badge.
- XP, niveau, OVR et badges sont **monotones croissants** : aucune règle métier
  ne peut les faire diminuer (pas de « decay », pénalité, perte de streak
  convertie en perte de points, badge révocable, etc.).
- Une série (streak) interrompue peut s'arrêter, mais sans effet négatif sur
  les acquis ; le ton de l'UI reste encourageant, jamais culpabilisant.

## 3. Archétype fixé définitivement

- L'archétype du joueur est choisi à la création de l'avatar et est
  **immuable** ensuite.
- Aucun use case, écran, migration ou option de debug ne permet de le modifier.
- Dans le domaine, l'archétype est un champ `final` sans `copyWith` ni setter
  qui le modifie après création.

## 4. Journal `events` immuable : aucun texte libre

- Le journal `events` est en **append-only** : aucune mise à jour ni
  suppression d'un événement existant.
- Il ne contient **que des identifiants et des métriques** (IDs, enums, codes,
  nombres, durées, horodatages).
- Aucun texte libre saisi par l'utilisateur (notes, noms, commentaires,
  descriptions…) ne doit y être écrit, même tronqué, haché ou chiffré. Ce type
  de contenu vit dans un stockage séparé, modifiable et supprimable par
  l'utilisateur, référencé par ID.
- Le schéma des événements est typé (pas de champ `String` libre / `Map`
  arbitraire) afin que la règle soit vérifiable à la compilation et par test.

## 5. Tests unitaires obligatoires

- Chaque règle métier doit être couverte par un **test unitaire** avant de
  passer à l'écran suivant.
- Les règles 2, 3 et 4 ci-dessus doivent chacune avoir des tests dédiés
  (non-régression des acquis après jour manqué, immutabilité de l'archétype,
  absence de texte libre dans `events`).
- `flutter analyze` sans erreur et `flutter test` au vert sont requis avant
  toute nouvelle fonctionnalité ou tout nouvel écran.
