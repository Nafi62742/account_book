# VaultQuest — Development Plan & Roadmap

**Vision:** Turn everyday money tracking and daily fund management into a rewarding game—helping you stay within daily budgets, build saving streaks, complete quests, and level up your personal Vault.

**Visual identity:** Keep the current color theme — the Royal Navy & Cobalt gradient identity (`colorPrime #051D72`, `colorBtn #2B4AB5`) with Vault Gold accents (`#F59E0B`) and the matching dark palette (`darkScaffold #0A1128`), all defined in `lib/core/theme/app_colors.dart`. New game UI work reuses these colors instead of introducing a new palette.

*Last updated: 2026-12-15*

---

## Phase 1: Foundation & Cleanup

- [x] Rename project, Dart package (`vault_quest`), bundle IDs (`com.vaultquest.app`), and all platform configs to **VaultQuest**.
- [x] Upgrade to **Flutter 3.50.0 / Dart 3.14.0**, latest packages, and Kotlin DSL Android Gradle.
- [x] Remove all external API (`mocki.io`) and Firebase dependencies so the app runs **100% locally** via `SharedPreferences`.
- [x] Fix startup flow (`Splash → WidgetTree → Footer/Login`), asset paths, `DetailsChart` date/tab bugs, and local CRUD for transactions & profile.
- [x] Reorganize `lib/` into a feature-based structure (`app/`, `core/`, `data/`, `features/`).
- [x] Store local passwords as salted PBKDF2-SHA256 hashes; plain-text passwords from older versions are converted on first launch.
- [x] Keep daily budget, budget history, currency and claimed quests **per player** instead of device-wide (old device-wide values are migrated). Dark mode stays device-wide because it also styles the login screen.
- [x] Changing a player's email moves their transactions and settings with it.
- [x] Clear all analyzer warnings and lints (`flutter analyze` reports no issues).
- [ ] Remove dead code: unused `core/widgets/page_footer.dart` (duplicate `Footer`), `core/theme/theme_manager.dart`, `data/repositories/auth_repository.dart`, `data/models/account_model.dart`, empty `auth_view_model.dart`, and the order/cart/medicine constants in `core/constants/app_constants.dart`.
- [x] Income has its own categories (Salary, Allowance, Business, Freelance, Investment, Gift, Refund, Other income); Spending and Vault Save share the spending list. CSV, Google Sheet sync and every screen look categories up by entry type. The demo vault deposit uses "Vault Savings".
- [ ] Migrate to `package:material_ui` / `package:cupertino_ui` once our widget dependencies (`get`, `pie_chart`, `dropdown_textfield`, `another_flushbar`, `flutter_spinkit`, `page_transition`) have moved off `flutter/material.dart`, then drop the `deprecated_member_use: ignore` line in `analysis_options.yaml`.
- [ ] Migrate local storage from `SharedPreferences` to SQLite (`drift` or `sqflite`) for richer queries and quest history.

---

## Phase 2: Daily Fund Management & External Input

See [Data & Sync Architecture](../architecture/data-and-sync.md) for the full design.

- [x] **Daily Fund Allowance:** editable daily spending limit with a live remaining-budget meter on the home dashboard.
- [x] **Budget history:** a budget change takes effect from that day only, so points already earned on earlier days never change.
- [x] **Configurable currency symbol** (৳ by default; also $, €, £, ¥, ₹), applied across the app.
- [x] **CSV import & export** (`Date,Type,Category,Amount,Memo`), with duplicate detection on import.
  - Export: share the `.csv` through the system share sheet on Android/iOS, save to Downloads on desktop, or copy to the clipboard anywhere.
- [ ] CSV import from a file on Android/iOS (e.g. via `file_picker` or the share sheet); today mobile import works by pasting CSV text only.
- [ ] Bank unspent daily funds into the **Vault** at day end (automatic rollover).
- [x] **Google Sheet two-way sync** (optional, Android/iOS): sign in with Google from the Profile screen; the app creates a sheet in the player's Drive (`drive.file` permission only) and syncs adds, edits and deletes both ways. The app still runs fully offline without it. Setup: [Google Sheets Sync Guide](../guides/google-sheets-sync.md).
- [ ] Do the one-time Google Cloud setup (client IDs) and test sync on a real Android device and on iOS.
- [ ] Sync settings too (daily budget, currency, claimed quests), e.g. in a second "Settings" tab.
- [ ] **WhatsApp Inbox Ingestion** (WhatsApp Cloud API webhook or Android notification/export parser) using shorthand messages like `450 food lunch`.

---

## Phase 3: Core Gamification Loop

See [Game UI & Experience Plan](../design/game-ui-plan.md) for the UX blueprint (colors: keep the current theme, see above).

- [x] **Vault Points & Levels:** points for money saved each day (1 point per 10 saved) with tier multipliers (Bronze / Silver / Gold Saver, No-Spend Hero); 500 points per level.
- [x] **Vault tiers:** Wooden Chest → Iron Safe → Silver Vault → Golden Treasury → Diamond Vault.
- [x] **Daily quests:** Daily Check-In, Guard Your Budget, Feed the Vault, Super Saver — claimable for bonus points. Rewards are defined once in `VaultGameEngine.questCatalog`.
- [x] **Streaks & Shields:** consecutive logged days within budget, streak point multiplier (up to +50%), one shield per 7-day best streak.
- [x] **Achievements & Badges:** 8 badges (first log, first vault save, savings, streak and points milestones).
- [x] **Fair scoring:** days without entries earn no points and count as saving nothing; quests can't be completed before logging today; an unlogged today doesn't break the current streak.
- [x] **Income doesn't score:** only Spending and Vault Save entries count as a check-in. Income-only days earn no points, don't extend streaks, don't complete quests and don't count toward a period's grade.
- [ ] A day where the player genuinely spent nothing still needs a Vault Save to count. Consider a "No spending today" check-in button.
- [ ] **Weekly quests / boss challenges** (e.g. *5-day under-budget streak*, *Save 15% of weekly income*).
- [ ] Use streak shields to protect a streak from a one-off emergency expense (currently counted but not spendable).
- [ ] Monthly report: Vault growth chart over time.

---

## Phase 4: Polish, Insights & Testing

- [x] Light & dark mode.
- [x] Navigation: Home, Stats, a round floating **+** button in the middle of the nav bar (opens Log Entry as a full-screen page), **Trophies** and **Profile**.
- [x] **Simplified UI, one place per feature:** Home shows only today (what's left of the limit, today's quests and entries); past periods are in Stats; level, streak and badges in Trophies; settings (daily limit, currency) in Profile. Adding and editing an entry use the same form. The old "More Details" edit screen, the duplicate saving meter and the duplicate notes field are gone.
- [x] **Colour use:** blue for selections, buttons and progress everywhere (dark mode included, which used amber before); pale gold only as small accents inside the navy cards. Entry rows are tinted by type (spending red, income blue, vault save teal).
- [x] **Adaptive text size** (`AppTextScale`, applied once in `MaterialApp.builder`): text is about 8–12% smaller on phones, smaller still on narrow screens, and larger on tablets, based on the screen's shorter side. The phone's own font setting still applies, kept between 0.8× and 1.3×.
- [x] Layout tests open every screen on a 320dp phone with 1.3× text, a normal phone, and an 800dp tablet, and fail on any overflow.
- [x] **Search entries** (Home header): find any entry by memo, category, type, amount or month, filter by type, and tap to edit. Replaces the old Home shortcut to analytics, which is now only in the nav bar.
- [x] **Trophy Room** tab: level ring, vault tier ladder, streaks and shields, savings progress, personal records, and badges with progress toward each one. Profile now holds only account, settings, CSV and Google Sheet sync.
- [x] **Treasury Analytics** redesign: the Stats tab shows the period picker and a net-balance overview (income / spending / vaulted, each compared with the previous period, plus the grade badge). Three rows below it open their own pages: **Spending vs. limit** (bar chart for the last 7 days, each day of the month, or each month of the year, and days within limit), **Breakdown** (category donut with ranked bars, per entry type) and **Entries** (the period's entries, filterable by type, tap to edit).
- [x] **Profile split into sub-pages:** the Profile tab shows the player card and three rows: **Preferences** (daily limit, currency, dark theme), **Data & Backup** (CSV export/import, Google Sheets sync) and **Account** (name, email, date of birth). Sub-pages share one layout (`AppSubPageScaffold`) and row style (`AppNavTile`).
- [x] **Friendlier Log Entry form:** the amount field takes focus on open and fills the card's width; the save button stays pinned above the keyboard; categories are wrapping chips that are all visible at once; date and note sit together in one card; the hint under the amount is one short line (red when spending goes over today's limit).
- [x] Daily / monthly / yearly period summaries with an S/A/B/C grade (`–` for periods with no entries).
- [ ] Micro-interactions from the game UI plan: animated counters, celebration overlay on quest claim and level-up, optional sound effects.
- [ ] Daily reminders / local notifications to log spending and claim quest rewards.
- [ ] Clean up localization files (`app_en.arb`, `app_ja.arb`) and move hard-coded UI strings (`AppStrings`) into them.
- [x] Unit tests for scoring, budget history, quests, streaks, period summaries, CSV round-trip, password hashing and per-player storage/migration.
- [x] Widget tests that open every tab and the add button in light and dark mode with real fonts, failing on any layout overflow.
- [ ] Widget tests for core flows (log a transaction, claim a quest, edit budget, export CSV).
- [ ] Update `docs/architecture/architecture.md` (still describes the old Firebase setup and folder layout).
- [x] Android build migrated to AGP's built-in Kotlin (`android.builtInKotlin=true`, Kotlin Gradle Plugin no longer applied in `android/app/build.gradle.kts`), as Flutter now requires.

---

## Research: apps to analyse

- [ ] **My Money** (Google Play): https://play.google.com/store/apps/details?id=com.raha.app.mymoney.free&hl=en. Analyse later for features, entry flow, reports and UI ideas that would fit VaultQuest.
