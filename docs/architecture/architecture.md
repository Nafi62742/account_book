# VaultQuest — Architecture

This document describes the current technical architecture of **VaultQuest** (`vault_quest`) and the target structure as the app evolves into a gamified daily fund management experience.

---

## 1. Tech Stack

| Layer | Technology |
| --- | --- |
| **Framework** | Flutter (`>=3.50.0`), Dart (`^3.14.0`) |
| **Auth & Cloud Storage** | Firebase (`firebase_core`, `firebase_auth`, `cloud_firestore`) |
| **State Management** | GetX (`get`), Provider (`provider`) |
| **Networking** | `http` (currently used for mock transaction endpoints; migrating to Firestore / local persistence) |
| **Visualization & UI** | `pie_chart`, `dropdown_textfield`, `flutter_spinkit`, `page_transition`, `another_flushbar`, `fluttertoast` |
| **Localization** | Flutter `gen-l10n` (`lib/l10n/app_en.arb`, `lib/l10n/app_ja.arb`) |
| **Android Build** | Kotlin DSL Gradle `9.5.0`, AGP `9.3.1`, Kotlin `2.4.20`, Java 17, `minSdk >= 23` |
| **Apple Build** | CocoaPods (`iOS >= 15.0`, `macOS >= 10.15`) |

---

## 2. Project Structure

```text
lib/
├── main.dart                     # App bootstrap, Firebase init, themes, localization, routing
├── widget_tree.dart              # Firebase Auth stream gate (Login vs. Footer shell)
├── routes/
│   ├── routes_name.dart          # Named route constants
│   └── routes.dart               # Route generator & page transitions
├── theme/
│   ├── theme_constants.dart      # Light & dark ThemeData definitions
│   └── theme_manager.dart        # Theme mode helpers
├── l10n/                         # ARB translation sources & generated AppLocalizations
├── res/                          # App constants, colors, gradients, categories, URLs, asset paths
├── Model/                        # Domain & data models + Firestore repositories
│   ├── user_model.dart
│   ├── user_repository.dart
│   ├── account_model.dart
│   ├── account_reporsitory.dart
│   └── account_api_model/
│       └── accounts.dart         # Transaction JSON model (income / spending / assets)
├── repository/
│   ├── auth.dart                 # FirebaseAuth wrapper (signIn, signUp, signOut, authStateChanges)
│   └── auth_repository.dart      # Scaffolded REST auth boilerplate (legacy)
├── Controllers/                  # GetX controllers (Profile, Home, SignIn, Splash, User)
├── view/
│   ├── innitial_view/
│   │   └── splash_screen.dart    # Animated VaultQuest splash screen
│   ├── auth_view/
│   │   ├── login.dart            # Email/password login
│   │   ├── registration_screen.dart # User registration
│   │   └── add_data.dart         # Add transaction screen
│   └── user_view/
│       ├── home_screen.dart      # Balance overview, monthly filter & transaction list
│       ├── details.dart          # Transaction detail & edit form
│       ├── details_chart.dart    # Tabbed pie charts (Income, Spending, Assets)
│       └── my_profile.dart       # User profile management & logout
├── utils/
│   ├── utils.dart                # Shared UI helpers, spacing, buttons, flushbars
│   └── Components/
│       ├── appBase.dart          # BottomAppBar + FAB navigation shell (Footer)
│       └── ...                   # Feature-specific UI components
└── pages/                        # Legacy screen prototypes (scheduled for removal)
```

---

## 3. Navigation & Data Flow

```mermaid
flowchart TD
    Main["main.dart (Firebase Init + MaterialApp)"] --> Splash["Splash Screen (Loading)"]
    Splash --> WidgetTree["WidgetTree (Auth StreamBuilder)"]
    WidgetTree -->|Unauthenticated| Login["Login / Registration"]
    WidgetTree -->|Authenticated| Footer["Footer Shell (BottomAppBar + FAB)"]
    Footer --> Home["HomePage (Dashboard & Monthly Ledger)"]
    Footer --> AddData["Add_data (Log Income / Spending / Assets)"]
    Footer --> Profile["MyProfile (User Info & Logout)"]
    Home --> Details["MoreDetails (Inspect / Edit Entry)"]
    Home --> Charts["DetailsChart (Income / Spending / Assets Pie Charts)"]
```

### Data Layers

1. **Authentication:** Managed by `Auth` (`lib/repository/auth.dart`) backed by `FirebaseAuth`.
2. **User Profiles:** Stored in Cloud Firestore (`users` collection) via `UserRepo` and accessed through `ProfileController`.
3. **Transactions (Current → Target):**
   - *Current:* Fetched from a mock REST endpoint (`AppUrl.apiUrl2`) and filtered client-side by the authenticated user's email.
   - *Target:* Persisted per-user in Cloud Firestore (`users/{uid}/transactions`) with offline caching, real-time balance recalculation, and full CRUD support.

---

## 4. Target Gamification Architecture

To support VaultQuest's core game loop for managing total and daily funds, the architecture will introduce a dedicated game-state layer alongside the financial ledger:

```text
lib/
├── features/
│   ├── ledger/         # Transactions, daily budgets, categories, monthly analytics
│   ├── quests/         # Daily & weekly spending/saving quests + completion engine
│   ├── vault/          # Vault level, XP progression, streak tracker, shields/rewards
│   ├── auth/           # Authentication & onboarding
│   └── profile/        # Player stats, achievements, theme & currency settings
```

### Core Game Entities (Planned)

- **DailyBudget:** User's daily spending allowance, calculated either manually or from monthly income/savings goals.
- **Quest:** Actionable daily/weekly challenges (e.g., *"Stay under daily budget"*, *"Log every expense today"*, *"No-spend day"*, *"Save ¥1,000 into Vault"*).
- **VaultProfile:** Tracks player `level`, `xp`, `currentStreak`, `longestStreak`, `vaultTier`, and unlocked `badges`.
- **LedgerEntry:** Unified transaction model (`income`, `spending`, `asset/saving`) linked to daily budget evaluation and quest triggers.
