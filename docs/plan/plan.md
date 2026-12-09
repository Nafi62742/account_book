# VaultQuest — Development Plan & Roadmap

**Vision:** Turn everyday money tracking and daily fund management into a rewarding game—helping you stay within daily budgets, build saving streaks, complete quests, and level up your personal Vault.

---

## Phase 1: Foundation & Cleanup (Completed / In Progress)

- [x] Rename project, Dart package (`vault_quest`), bundle IDs (`com.vaultquest.app`), and all platform configs to **VaultQuest**.
- [x] Upgrade to **Flutter 3.50.0 / Dart 3.14.0**, latest packages, and Kotlin DSL Android Gradle (`9.5.0`).
- [x] Remove all external API (`mocki.io`) and Firebase dependencies so the app runs **100% locally** via `SharedPreferences`.
- [x] Fix startup flow (`Splash → WidgetTree → Footer/Login`), asset paths, `DetailsChart` date/tab bugs, and local CRUD for transactions & profile.
- [ ] Migrate local storage from `SharedPreferences` to SQLite (`drift` or `sqflite`) for richer queries and quest history.
- [ ] Clean up remaining lint infos/warnings across `lib/`.

---

## Phase 2: Daily Fund Management & External Input Sync

See [Data & Sync Architecture](../architecture/data-and-sync.md) for the full design.

- [ ] Add **Daily Fund Allowance ("Daily HP")**:
  - Set a daily spending limit (manual or auto-calculated from monthly budget).
  - Show a live **Daily Remaining Budget** bar on the home dashboard.
  - Rollover or bank unspent daily funds directly into the **Vault**.
- [ ] Unify currency formatting (configurable currency symbol).
- [ ] Add **Google Sheet Sync** (via free Google Apps Script Web App or Google Sheets API) to pull daily money entries into VaultQuest.
- [ ] Add **WhatsApp Inbox Ingestion** (via lightweight WhatsApp Cloud API webhook or Android notification/export parser) using shorthand messages like `450 food lunch`.

---

## Phase 3: Game UI Overhaul & Core Gamification Loop

See [Game UI & Experience Plan](../design/game-ui-plan.md) for the visual & UX blueprint.

- [ ] **Game UI Theme & HUD:** Dark RPG treasury palette, chunky pressable cards/buttons, Player XP bar, Streak flame counter, and Daily HP bar.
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
