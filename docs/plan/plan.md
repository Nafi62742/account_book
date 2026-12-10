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

## Phase 2: Daily, Monthly & Yearly Fund Tracking + External Sync

See [Data & Sync Architecture](../architecture/data-and-sync.md) for the full design.

- [ ] Add **Daily, Monthly & Yearly Tracking:**
  - Track daily spending and saving alongside aggregated **Monthly** and **Yearly** summaries and charts.
  - Set a **Daily Spending Limit / Saving Target** (manual or auto-calculated from monthly budget).
  - Show a live **Daily Remaining Budget & Projected Points** meter on the home dashboard.
  - Bank unspent daily funds directly into the **Vault** for bonus points.
- [ ] Unify currency formatting (configurable currency symbol).
- [ ] Add **Google Sheet Sync** (via free Google Apps Script Web App or Google Sheets API) to pull daily money entries into VaultQuest.
- [ ] Add **WhatsApp Inbox Ingestion** (via lightweight WhatsApp Cloud API webhook or Android notification/export parser) using shorthand messages like `450 food lunch`.

---

## Phase 3: Gamified Saving Loop & Targeted UI Upgrades

See [UI Evolution & Gamified Experience Plan](../design/game-ui-plan.md) for the visual & UX blueprint (preserving your Royal Navy & Cobalt Gradient theme while upgrading key screens).

- [ ] **Save-More-Earn-More Daily Points Engine:**
  - Award daily points proportional to how much money the user saves each day (unspent daily allowance + direct Vault deposits).
  - Add daily saving-rate tier multipliers (`1.25×` / `1.5×` / `2.0×` / `2.5×` no-spend day) and streak multipliers to keep users excited to save more.
  - Level up the Vault through tiers (*Wooden Chest → Iron Safe → Silver Vault → Golden Treasury → Diamond Vault*).
- [ ] **Upgraded Navigation Bar (`appBase.dart`):** Modernize the bottom navigation bar with Royal Navy active indicators, smooth transitions, and a sleek gradient center `+` button.
- [ ] **Redesigned Data Adding Page (`add_data.dart`):** Fast Spend / Save / Income mode switcher, icon-based category grid, quick amount chips, live `+Points` impact preview, and celebratory save feedback.
- [ ] **Redesigned User Profile Page (`my_profile.dart`):** Vault Status hero card (tier, level, total points), Daily/Monthly/Yearly saved stats, Achievements & Badges grid, Streak Shields, and clean Account/Budget settings.
- [ ] **Home Dashboard Polish (`home_screen.dart`):** Keep your signature gradient hero card and light-card aesthetic; add Daily/Monthly/Yearly switcher, Level/Points/Streak header pills, XP bar, and compact Daily Quests strip.
- [ ] **Daily & Weekly Quests + Streaks & Shields:**
  - Auto-generated saving challenges (e.g., *Save 25%+ of today's budget*, *Log every entry today*, *5-day saving streak*).
  - Earn **Streak Shields** from milestones to protect streaks against one-off emergency expenses.

---

## Phase 4: Polish, Insights & Testing

- [ ] Polish dashboard, charts, and a cohesive navy-and-amber dark mode counterpart to the existing light theme.
- [ ] Add daily reminders / local notifications to log spending and claim quest rewards.
- [ ] Clean up localization files (`app_en.arb`, `app_ja.arb`) to remove leftover template strings and cover all VaultQuest copy.
- [ ] Add unit tests for budget calculations, XP/leveling math, and quest completion rules, plus widget tests for core flows.
