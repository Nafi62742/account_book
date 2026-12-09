# VaultQuest — Development Plan & Roadmap

**Vision:** Turn everyday money tracking and daily fund management into a rewarding game—helping you stay within daily budgets, build saving streaks, complete quests, and level up your personal Vault.

---

## Phase 1: Foundation & Cleanup (Completed / In Progress)

- [x] Rename project, Dart package (`vault_quest`), bundle IDs (`com.vaultquest.app`), and all platform configs to **VaultQuest**.
- [x] Upgrade to **Flutter 3.50.0 / Dart 3.14.0**, latest packages (Firebase 7.x), and Kotlin DSL Android Gradle (`9.5.0`).
- [ ] Configure a dedicated Firebase project for `com.vaultquest.app` and replace `android/app/google-services.json`.
- [ ] Fix startup flow & existing bugs:
  - Point `initialRoute` in `lib/main.dart` to `RoutesName.splash` → `RoutesName.widget_tree` (instead of `MyProfile`).
  - Complete user registration (`registration_screen.dart`), transaction creation (`add_data.dart`), and transaction editing/deletion (`details.dart`).
  - Fix `DetailsChart` date header (`dateIndex` check) and move `TabController` initialization into `initState` / `dispose`.
  - Fix `HomePage` index-0 category bug and separate the Memo / Admin Memo controllers in `details.dart`.
  - Remove legacy duplicate screens under `lib/pages/` and unused boilerplate under `lib/data/`.

---

## Phase 2: Real Ledger & Daily Fund Management

- [ ] Replace the `mocki.io` API with real **Cloud Firestore** storage (`users/{uid}/transactions`) with offline persistence enabled.
- [ ] Add **Daily Fund Allowance**:
  - Set a daily spending limit (manual or auto-calculated from monthly budget).
  - Show a live **Daily Remaining Budget** progress bar on the home dashboard.
  - Rollover or bank unspent daily funds directly into the **Vault**.
- [ ] Unify currency formatting (configurable currency symbol instead of mixed `$` and `¥`).
- [ ] Add category management for Income, Spending, and Vault Savings/Assets.

---

## Phase 3: Core Gamification Loop

- [ ] **XP & Vault Leveling:**
  - Earn XP for logging transactions, staying under daily budget, and transferring leftover funds to savings.
  - Level up the Vault through visual tiers (e.g., *Wooden Chest → Iron Safe → Silver Vault → Golden Treasury*).
- [ ] **Daily & Weekly Quests:**
  - Auto-generated daily quests (e.g., *Log at least 1 entry*, *Stay under today's fund limit*, *Zero impulse spending*).
  - Weekly boss/milestone challenges (e.g., *5-day under-budget streak*, *Save 15% of weekly income*).
- [ ] **Streaks & Shields:**
  - Track consecutive days of staying within daily funds.
  - Earn "Streak Shields" from milestones to protect against one-off emergency expenses.
- [ ] **Achievements & Badges:**
  - Unlockable badges for savings milestones, first week logged, 30-day streak, debt-free month, etc.

---

## Phase 4: Polish, Insights & Testing

- [ ] Redesign dashboard and charts around the **VaultQuest** theme (light & dark mode).
- [ ] Add daily reminders / local notifications to log spending and claim quest rewards.
- [ ] Clean up localization files (`app_en.arb`, `app_ja.arb`) to remove leftover template strings and cover all VaultQuest copy.
- [ ] Add unit tests for budget calculations, XP/leveling math, and quest completion rules, plus widget tests for core flows.
