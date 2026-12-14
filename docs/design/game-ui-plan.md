# VaultQuest — Game UI & Experience Plan

Right now, VaultQuest looks like a standard form-based utility app. To make it **look and feel like a real game**, every screen should reinforce a cohesive RPG/treasury theme where your daily funds act like game resources.

---

## 1. Visual Identity & Theme Overhaul

### Color Palette (Dark-First RPG Treasury)

> **Decision (2026-12-14):** keep the app's current color theme — Royal Navy & Cobalt gradients with Vault Gold accents, defined in `lib/core/theme/app_colors.dart`. The palette below was an earlier proposal and is **not** being adopted; the game metaphors and interactions in the rest of this document still apply using the existing colors.

| Role | Color | Usage |
| --- | --- | --- |
| **Deep Slate / Obsidian** | `#0F172A` / `#1E293B` | Main canvas and card surfaces (makes gold & neon accents pop) |
| **Vault Gold** | `#F59E0B` / `#FBBF24` | Coins, XP bars, level badges, Vault tier highlights |
| **Emerald Mana (Income / Safe)** | `#10B981` | Income, remaining daily budget when healthy, completed quests |
| **Crimson Damage (Overspend)** | `#EF4444` | Overspending alerts, budget "damage", broken streak warning |
| **Arcane Indigo (Primary CTA)** | `#6366F1` | Buttons, active tabs, quest cards |

### Typography & Tactile Feel

- **Headings & Numbers:** Bold, geometric or game-inspired display font (e.g., `Cinzel`, `Space Grotesk`, or `Fredoka` via `google_fonts`) with tabular numerals (`FontFeature.tabularFigures()`) so coin/balance counters animate cleanly.
- **Chunky Game Surfaces:** Replace flat `Container` cards with **layered bevel cards** (subtle bottom border shadow, 2px glowing or metallic outline, rounded corners) and **3D-style pressable buttons** that depress on tap.

---

## 2. Core Game Metaphors on Every Screen

### Home Screen → **The Vault HUD**

Replace the plain blue balance box with a **Player HUD**:

- **Top Player Bar:** Avatar / Vault Tier badge (e.g., `Lv. 4 Iron Safe`), **XP Progress Bar** (`340 / 500 XP`), and a **Flame Streak Counter** (`🔥 7d`).
- **Daily Fund "HP Bar" (Hero Widget):**
  - Shows **Today's Remaining Funds** as a health/shield bar (e.g., `¥1,800 / ¥2,500 left today`).
  - Turns Green → Amber → Red as you spend, making staying under budget feel like protecting your HP.
  - At the end of the day, any leftover HP converts into **Vault Gold + Bonus XP**.
- **Active Quests Strip:** 2–3 compact quest cards right below the HUD (e.g., *"Log 1 expense (+20 XP)"*, *"Stay under daily limit (+50 XP)"*, *"No-Spend Coffee Challenge (+40 XP)"*) with claimable reward buttons.
- **Recent Loot & Expense Feed:** Styled like an RPG activity log (`-¥450 Food • -18% Daily HP`, `+¥2,000 Vault Deposit • +30 XP`).

### Add Transaction Screen → **Quick Loot / Spend Modal**

- Replace the long form with a **fast bottom sheet**:
  - Big chunky **Spend / Income / Vault Save** toggle pills.
  - Icon-based **Category Grid** (clickable game-style badges instead of a plain dropdown).
  - Quick numeric keypad or preset chips (`+100`, `+500`, `+1000`).
  - Instant floating **`+15 XP`** toast + haptic feedback on save.

### Charts Screen → **Treasury Analytics & Quest Log**

- Keep the monthly selector and pie charts, but frame them as **Monthly Guild Report**:
  - Category breakdown ring chart with custom icons.
  - **Monthly Grade (`S / A / B / C`)** based on how many days you stayed within your daily budget.
  - **Vault Growth Chart** showing savings accumulating over time.

### Profile Screen → **Adventurer Sheet & Trophy Room**

- Display **Vault Tier Evolution** artwork (*Wooden Chest → Iron Safe → Silver Vault → Golden Treasury → Dragon's Hoard*).
- **Achievements / Badges Grid** (locked silhouettes vs. unlocked glowing badges).
- **Streak Shields** inventory (earned every 7-day streak).
- Settings for **Daily Budget Limit**, **Currency Symbol**, **Sync Source (Google Sheet / WhatsApp)**, and **Dark/Light Theme**.

---

## 3. Juice, Micro-Interactions & Polish

Small animations make the biggest difference in feeling like a game:

- **Animated Counters:** Balance, daily remaining funds, and XP numbers roll up/down smoothly (`TweenAnimationBuilder`).
- **Haptic Feedback:** `HapticFeedback.lightImpact()` on category taps, `mediumImpact()` on saving an expense, `heavyImpact()` on leveling up.
- **Celebration Overlays:** Confetti or coin-burst animation (`confetti` or `lottie` package) when claiming a quest or leveling up your Vault.
- **Optional Sound Effects:** Subtle coin clink / level-up chime (toggleable in settings).

---

## 4. Recommended Implementation Order

1. **Theme & Shared Game Components:** Create a `lib/theme/game_theme.dart` + reusable `GameCard`, `ChunkyButton`, `XpProgressBar`, and `DailyHpBar` widgets.
2. **Home HUD Redesign:** Upgrade `home_screen.dart` to show the Vault Level, Streak, Daily HP Bar, and Active Quests.
3. **Fast Expense Bottom Sheet:** Replace `add_data.dart` with a 3-second icon-driven quick logger.
4. **Quest & XP Engine:** Wire real XP awards, daily budget checks, and level-up celebrations into `LocalDatabase`.
5. **Trophy Room & Polish:** Add badges, Vault tier illustrations, animations, and optional sound effects.
