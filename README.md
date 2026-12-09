# VaultQuest

**VaultQuest** is a gamified personal finance Flutter app designed to make managing your total funds and daily spending engaging, consistent, and rewarding.

---

## What VaultQuest Does

Instead of treating budgeting like a chore, VaultQuest turns daily money management into a game:

- **Track Your Ledger:** Log daily **income**, **spending**, and **assets/savings** with categories, dates, and memos.
- **Manage Daily Funds:** Set a daily spending allowance, monitor your remaining balance in real time, and bank unspent funds into your Vault.
- **Complete Quests & Build Streaks:** Earn XP by logging expenses, staying under your daily limit, and completing daily/weekly financial quests.
- **Level Up Your Vault:** Grow your Vault tier, maintain under-budget streaks, and unlock achievements as your financial habits improve.
- **Visualize Your Progress:** Inspect monthly summaries and category breakdowns with interactive pie charts.

---

## Documentation

Detailed technical documentation lives in the [`docs/`](docs/) directory:

- **[Architecture](docs/architecture/architecture.md)** — Tech stack, folder structure, navigation flow, data layers, and target gamification design.
- **[Development Plan](docs/plan/plan.md)** — Phased roadmap from bug fixes and Firestore ledger migration to quests, streaks, and Vault leveling.

---

## Getting Started

### Prerequisites

- **Flutter:** `>=3.50.0`
- **Dart:** `^3.14.0`
- A configured Firebase project (for Authentication and Cloud Firestore)

### Setup & Run

```bash
# 1. Install dependencies & generate localization files
flutter pub get

# 2. Run on a connected device or emulator
flutter run
```

### Firebase Note

Before releasing or using your own backend, register the package ID `com.vaultquest.app` in the Firebase Console and replace `android/app/google-services.json` (and add `ios/Runner/GoogleService-Info.plist` for iOS).
