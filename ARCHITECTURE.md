# MyJourney — Architecture

Clean Architecture, organisée **feature-first**. Application **100 % offline-first** :
aucune dépendance réseau, polices et assets embarqués.

```text
lib/
├── main.dart                 # Point d'entrée (MaterialApp + thème + flag a11y)
├── core/                     # Code transverse, sans logique métier de feature
│   ├── theme/app_theme.dart  # Tokens couleurs, typo, grille 8 px, motion/a11y
│   ├── constants/
│   ├── errors/               # Failures / exceptions communes
│   ├── utils/
│   └── widgets/              # Widgets UI partagés
└── features/
    └── <feature>/
        ├── domain/           # Pur Dart : entities, repositories (abstraits), usecases
        ├── data/             # models (DTO), datasources (locales), repositories (impl)
        └── presentation/     # pages, widgets, state (ViewModel / notifier)
```

## Règles de dépendance

`presentation → domain ← data`

- `domain` ne dépend de rien (ni Flutter, ni `data`).
- `data` implémente les contrats de `domain` (sources locales uniquement).
- `presentation` consomme `domain` (use cases) et `core`.
- Une feature n'importe jamais le `data/` ou `presentation/` d'une autre feature.

## Cibles plateformes

| Plateforme | Valeur |
|---|---|
| Android minSdk | 29 (Android 10) |
| Android targetSdk / compileSdk | 36 |
| iOS minimum | 16.0 |

Permission `INTERNET` : absente du manifest `main`, présente uniquement dans
`debug`/`profile` (outillage Flutter), et explicitement retirée en `release`
via `android/app/src/release/AndroidManifest.xml`.
