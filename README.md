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

- **[Architecture](docs/architecture/architecture.md)** — Tech stack, folder structure, navigation flow, and target gamification structure.
- **[Data & Sync Strategy](docs/architecture/data-and-sync.md)** — Local-first vs. backend API guidance, plus plans for Google Sheets and WhatsApp inbox tracking.
- **[Game UI Plan](docs/design/game-ui-plan.md)** — Visual theme, RPG HUD, Daily HP bar, quests, and animation blueprint.
- **[Development Plan](docs/plan/plan.md)** — Phased roadmap from local ledger and sync to quests, streaks, and Vault leveling.
- **[Build Android APK Guide](docs/guides/build-apk.md)** — Step-by-step instructions for building and installing Debug, Release, and Split APKs.
- **[Google Sheets Sync Guide](docs/guides/google-sheets-sync.md)** — Optional sign-in with Google to sync entries both ways with a sheet in your Drive (one-time Google Cloud setup).

---

## Getting Started

### Prerequisites

- **Flutter:** `>=3.50.0`
- **Dart:** `^3.14.0`
- Runs **100% locally** out of the box (no external API or Firebase setup required)

### Setup & Run

```bash
# 1. Install dependencies & generate localization files
flutter pub get

# 2. Run on a connected device or emulator
flutter run
```

### Local Demo Account

On first launch, VaultQuest seeds a local demo player (`player@vaultquest.local` / `password`) with sample transactions stored locally via `SharedPreferences`. You can log out, register new local accounts, and add/edit/delete transactions completely offline.
