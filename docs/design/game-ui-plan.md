# VaultQuest — UI Evolution & Gamified Saving Experience Plan

VaultQuest helps users track their **daily, monthly, and yearly spending and saving** inside an exciting game loop where **the more money you save each day, the more points you earn**.

The app preserves your unique **Royal Navy & Cobalt Gradient** (`#051D72` → `#4567E1`), crisp white canvas, and soft `#F3F5F7` card aesthetic on the core dashboard—while **redesigning the Data Adding page, User Profile page, and Navigation Bar** to feel modern, fast, and rewarding.

---

## 1. Preserving & Elevating Your Visual Identity

### Core Palette (Built on Your Existing `AppColors`)

| Role | Color | Source / Usage |
| --- | --- | --- |
| **Canvas & Soft Cards** | `#FFFFFF` / `#F3F5F7` (`colorCard`) | Clean white scaffold and soft gray-blue rounded cards |
| **Royal Navy Primary** | `#051D72` (`colorPrime`) | Headers, active nav indicators, outlined selectors, key borders |
| **Cobalt Action & Gradient** | `#2B4AB5` (`colorBtn`) / `#051D72` → `#4567E1` | Signature gradient hero card, primary CTAs, and upgraded center `+` button |
| **Ink Text** | `#0C1353` (`colorTextB`) / `#FFFFFF` (`colorTextW`) | High-contrast navy ink on light surfaces; crisp white on gradient surfaces |
| **Vault Gold Accent** | `#F59E0B` / `Colors.amber` (`blackAccent`) | Points counters, Vault tier badges, streak flames, and saving-tier bonuses |
| **Saving / Healthy** | `Colors.teal` (`snackBarGood`) | Money saved, healthy daily budget bar, points earned |
| **Warning / Overspend** | `#C52736` (`colorBtnError`) | Overspending alerts, depleted daily budget, streak risk |

### Typography & Tactile Polish

- Keep your clean text hierarchy and add **tabular numerals** (`FontFeature.tabularFigures()`) so animated balances, saved amounts, and point counters never jitter.
- Refine card corners (`12–16px`), subtle navy-tinted shadows, and smooth micro-animations while keeping the light-first brand as the default (with a cohesive navy-and-amber upgrade for `MyThemes.darkTheme`).

---

## 2. Core Game Loop: Save More, Earn More Points Every Day

Everything revolves around making saving money genuinely exciting every single day:

### Daily Saving → Points Formula

- **Proportional Saving Points:** Every day has a **Daily Spending Limit / Fund Allowance**. Whatever you **don't spend** (or directly deposit into **Vault Savings**) earns points proportional to the amount saved (e.g., `1 pt per ¥10 saved`, configurable per currency).
- **Daily Saving Rate Multipliers (Excitement Boost):**
  - Save **20%+** of today's budget → **1.25× Points** (*Bronze Saver*)
  - Save **40%+** of today's budget → **1.5× Points** (*Silver Saver*)
  - Save **60%+** of today's budget → **2.0× Points** (*Gold Saver*)
  - **No-Spend Day** → **2.5× Points + Bonus Chest**
- **Streak Multiplier:** Consecutive days of staying under budget & saving build a streak (`🔥 3d`, `7d`, `30d`), adding a progressive point bonus (`+10%` per streak tier) and unlocking **Streak Shields**.
- **Vault Tiers & Leveling:** Accumulated points level up your Vault (*Wooden Chest → Iron Safe → Silver Vault → Golden Treasury → Diamond Vault*).

---

## 3. Screen-by-Screen Plan

### Home Screen (`home_screen.dart`) — *Keep & Enhance Your Signature Layout*

Preserve your familiar layout (Greeting + Chart button → Royal Blue Gradient Hero Card → Period Switcher → Transaction List) and layer in Daily/Monthly/Yearly tracking + game feedback:

- **Header Row:** User name + compact **Vault Level (`Lv. 4`)**, **Total Points (`1,420 pts`)**, and **Streak (`🔥 7d`)** pills alongside the pie chart button.
- **Timeframe Switcher (`Daily` | `Monthly` | `Yearly`):**
  - Clean segmented control matching your Royal Navy border style so the user can instantly inspect **Today's**, **This Month's**, or **This Year's** spending, saving, and points earned.
- **Hero Balance Card (Your Signature Gradient Card):**
  - Shows **Total Balance / Saved**, **Income**, and **Spending** for the active period (`Daily` / `Monthly` / `Yearly`).
  - Slim **Vault Points Progress Bar** (Gold) along the bottom edge showing progress to the next Vault tier.
- **Daily Saving & Points Meter Card:**
  - Directly below the hero card, a `#F3F5F7` card showing **Today's Remaining Budget** (Teal → Amber → Crimson) and a live **Projected Daily Points** readout (e.g., *"Save ¥1,400 today → +175 pts (1.25×)"*) so the user immediately sees how spending less boosts today's reward.
- **Compact Daily Quests Strip:** 2–3 bite-sized daily saving challenges with claimable bonus points.
- **Transaction List:** Keep your `#F3F5F7` cards, upgraded with category icons, clear Spend / Income / Save badges, and cleaner spacing.

### Upgraded Navigation Bar (`appBase.dart`) — *Redesigned*

Upgrade the current `BottomAppBar` + oversized FAB into a sleek, modern navigation shell styled in your Royal Navy & Cobalt palette:

- **Refined Floating / Docked Bar:** Crisp white surface with subtle navy shadow, smooth rounded top corners (or floating pill bar), and animated active indicator pills (`#051D72` / `#2B4AB5`).
- **Clear Navigation Tabs:**
  - **Home** (Dashboard & Daily/Monthly/Yearly Ledger)
  - **Stats** (Monthly & Yearly Charts, Saving Trends, Grades)
  - **Center `+` Action Button:** Sleek Royal Blue Gradient circular/squircle button (`#051D72 → #4567E1`) with subtle glow/elevation to open the Add screen fast.
  - **Quests / Vault** (optional 4th tab, or integrated into Home & Profile to keep a clean 3-item + center button layout)
  - **Profile** (Vault Hub, Badges & Settings)
- Smooth haptic tap feedback and proper active-state highlighting for all tabs.

### Data Adding Page (`add_data.dart`) — *Redesigned*

Replace the plain text/dropdown form with a fast, engaging entry screen in your Royal Navy palette:

- **Top Mode Toggle Pills:** Large, tactile **Spend** (`#C52736` accent) / **Save to Vault** (`Colors.teal` accent) / **Income** (`#2B4AB5` accent) switcher.
- **Hero Amount Input + Quick Chips:** Large centered tabular-numeral amount display with quick-tap chips (`+100`, `+500`, `+1000`, `+5000`) and optional shorthand parser (`450 food lunch`).
- **Live Points Impact Preview:**
  - When logging a **Vault Save**, show an exciting preview pill (e.g., **`+200 Vault Points!`**).
  - When logging **Spending**, show how much of today's budget & projected daily points remain.
- **Icon-Driven Category Grid:** Selectable rounded `#F3F5F7` tiles with icons (instead of a slow dropdown), highlighting in Royal Navy/Cobalt when selected.
- **Compact Date & Memo Row:** Clean inline date chip (defaults to Today) + optional note field.
- **Gradient Save CTA:** Full-width Royal Blue Gradient button that triggers haptic feedback and an animated **`+Points` celebration toast**.

### User Profile Page (`my_profile.dart`) — *Redesigned*

Transform the current raw account-edit form into a rewarding **Vault & Player Profile Hub**:

- **Vault Status Hero Card (Royal Blue Gradient):**
  - Avatar/initials, user name, current **Vault Tier** (*Iron Safe*, *Silver Vault*, etc.), **Level**, **Total Points**, and animated XP bar to next tier.
- **Saving Milestones Summary Row:** 3 crisp `#F3F5F7` stat cards showing **Today Saved**, **This Month Saved**, and **This Year Saved** (plus current & best streak).
- **Achievements & Streak Shields Section:**
  - Unlockable badge grid (*First Save*, *7-Day Saver*, *No-Spend Hero*, *Monthly Goal Crushed*, *Yearly Vault Master*) + active Streak Shields count.
- **Quick Settings & Preferences:**
  - **Daily Budget / Saving Target** editor, **Currency Symbol**, **Sync Settings (Google Sheet / WhatsApp)**, and **Light/Dark Theme** toggle.
- **Account Details (Clean Sub-section / Sheet):**
  - Move the editable Name, Email, DOB, Password fields, and Logout button into a neat expandable card or "Edit Account" sheet so the main profile feels like a real player dashboard rather than a form.

### Charts & Analytics (`details_chart.dart`) — *Enhanced*

- Support **Daily**, **Monthly**, and **Yearly** toggles (not just monthly).
- Category breakdown pie/ring charts for Income, Spending, and Savings.
- **Monthly & Yearly Saving Grade (`S / A / B / C`)** and **Vault Growth / Points Earned Over Time** chart.

---

## 4. Micro-Interactions & Excitement Polish

- **Animated Counters:** Smooth `TweenAnimationBuilder` roll-ups for balances, saved totals, and daily points.
- **Haptic Feedback:** Light tap on category/tab selection, medium on saving a transaction, heavy on leveling up or hitting a daily saving tier.
- **Celebrations:** Subtle confetti / gold burst when claiming daily saving points, unlocking a badge, or reaching a new Vault tier.

---

## 5. Recommended Implementation Order

1. **Points & Saving Engine + Timeframe Queries:** Add daily budget/saving target, **Save-More-Earn-More** daily points calculation (proportional points + tier & streak multipliers), and Daily / Monthly / Yearly aggregation in local storage.
2. **Upgraded Navigation Bar (`appBase.dart`):** Build the sleek Royal Navy bottom nav bar with active pills and gradient center `+` button.
3. **Redesigned Data Adding Page (`add_data.dart`):** Build the fast Spend / Save / Income entry screen with icon category grid, quick chips, and live points preview.
4. **Home Dashboard Upgrade (`home_screen.dart`):** Add Daily/Monthly/Yearly switcher, Level/Points/Streak header pills, XP bar on the hero card, and the Daily Saving & Points Meter card.
5. **Redesigned User Profile (`my_profile.dart`) & Charts (`details_chart.dart`):** Build the Vault Profile Hub (tier card, Daily/Monthly/Yearly saved stats, badges, settings, account edit sheet) and add Yearly/Monthly analytics + grades.
