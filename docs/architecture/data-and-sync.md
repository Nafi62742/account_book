# VaultQuest — Data Strategy, Backend & External Input Sync

This document answers two core questions for **VaultQuest**:

1. How should data be stored—do you need a separate hosted backend API?
2. How can VaultQuest automatically ingest daily expenses from a **Google Sheet** or a **WhatsApp chat/inbox**?

---

## 1. Do You Need a Separate Backend API?

**Short answer: Start local-first with no backend; add a lightweight backend only when you want automated WhatsApp ingestion or multi-device sync.**

### Recommended Progression

| Stage | Storage / Backend | Pros | When to Use |
| --- | --- | --- | --- |
| **Stage 1 (Now): Local-First** | SQLite (`drift` or `sqflite`) + `shared_preferences` | 100% offline, instant UI, free, zero server maintenance | Building the core game loop, daily budgets, streaks, and UI |
| **Stage 2: Google Sheets Sync** | Local DB + Google Sheets API (or Google Apps Script Web App) | Free, you can type expenses in Google Sheets from any phone/PC, no server to host | When you want a quick spreadsheet inbox synced into VaultQuest |
| **Stage 3: Lightweight Backend** | **Supabase** (Postgres + Edge Functions) or **Cloudflare Workers / FastAPI** | Real-time sync across devices, secure webhooks for WhatsApp, scheduled daily quest resets | When you want **WhatsApp bot ingestion**, cloud backup, or multi-device play |

### Why Upgrade from `SharedPreferences` to SQLite (`drift` / `sqflite`)?

- `SharedPreferences` is fine for settings and small prototypes, but a money-management game needs **date-range queries**, **category totals**, **daily budget rollups**, and **quest history**.
- A local SQLite database (`drift` or `sqflite`) acts as the **source of truth** on your phone so the app always opens instantly offline, even if you later sync with Google Sheets or a backend API.

---

## 2. Option A: Syncing From a Google Sheet (Recommended First)

> **Implemented** with approach A2 (Google sign-in + Sheets API, `drive.file` permission). Setup: **[Google Sheets Sync Guide](../guides/google-sheets-sync.md)**.

Using a Google Sheet as your daily expense inbox is the **easiest, cheapest, and most reliable** external input method—and it requires **no hosted backend server**.

### How It Works

1. Create a Google Sheet named `VaultQuest Daily Funds` with columns:
   - `Date` (`2026-12-09`)
   - `Type` (`Spending` / `Income` / `Saving`)
   - `Category` (`Food`, `Transport`, etc.)
   - `Amount` (`450`)
   - `Memo` (`Coffee & snack`)
   - `Synced` (`TRUE` / blank — optional, or deduplicate by row number / hash)
2. **Two ways to connect Flutter to the Sheet:**
   - **Approach A1 — Google Apps Script Web App (Simplest, Free):**
     - Attach a ~30-line Google Apps Script to your Sheet that exposes `GET` (return rows as JSON) and `POST` (append a new row from VaultQuest) protected by a secret token.
     - VaultQuest calls that HTTPS endpoint on pull-to-refresh or app launch and imports new rows into local SQLite.
   - **Approach A2 — Google Sheets API + OAuth (`googleapis`):**
     - Sign in with Google inside VaultQuest and read/write the spreadsheet directly via the official Google Sheets REST API.
3. **Sync Flow:**

```mermaid
flowchart LR
    Sheet["Google Sheet (Daily Input)"] -->|JSON via Apps Script or Sheets API| Sync["VaultQuest Sync Service"]
    Sync -->|Deduplicate by Row ID| LocalDB["Local SQLite Ledger"]
    LocalDB --> GameEngine["Quest & XP Engine"]
    GameEngine --> UI["VaultQuest Game HUD"]
```

### Why Start Here

- Zero hosting cost and zero WhatsApp policy friction.
- Works on Android, iOS, and desktop immediately.
- You can log expenses in Google Sheets (or via a Google Form linked to the Sheet) and VaultQuest will pull them in and award XP/update your daily HP bar automatically.

---

## 3. Option B: Tracking a Specific WhatsApp Chat / Inbox

WhatsApp does **not** allow third-party apps to directly read your personal WhatsApp chat database for security/privacy reasons. To ingest messages from a specific WhatsApp chat (e.g., a "Daily Funds" self-chat or group), there are **three realistic approaches**:

### Approach B1 — Official WhatsApp Business Cloud API Bot (Best & Cross-Platform)

- **How it works:**
  1. Set up a free Meta **WhatsApp Cloud API** test/business number (you message this bot like any contact, e.g., `120 food lunch` or `+5000 income freelance`).
  2. Host a **tiny webhook backend** (e.g., Supabase Edge Function, Cloudflare Worker, or small Node/Python API on Render/Fly.io).
  3. When you send a message to your VaultQuest WhatsApp number, Meta sends a webhook to your backend → backend parses the text (`amount`, `category`, `type`, `memo`) → saves it to Postgres/Supabase (or appends it to your Google Sheet!).
  4. VaultQuest pulls the new entries and triggers XP/quest rewards.
- **Pros:** Reliable, works on Android + iOS, doesn't break with WhatsApp updates.
- **Cons:** Requires a lightweight hosted webhook (free tier is plenty for personal use).

### Approach B2 — Android Notification Listener (Android-Only, Zero Backend)

- **How it works:**
  1. Build a small Android `NotificationListenerService` (via a Flutter platform channel or plugin).
  2. Filter incoming notifications where `packageName == "com.whatsapp"` AND `title == "My Funds"` (a dedicated WhatsApp group or specific contact).
  3. Parse the notification text locally (e.g., `250 coffee` → Spending, 250, Food, "coffee") and save straight into VaultQuest's local DB.
- **Pros:** 100% local, zero backend cost.
- **Cons:** Android-only; only catches *incoming* notifications (messages you send to yourself in "Message Yourself" don't trigger a notification, so you'd need a 2-person group or another sender); may miss messages if notifications are muted or bundled.

### Approach B3 — WhatsApp Chat Export Import (Manual Fallback)

- Export a specific WhatsApp chat (`Export Chat → Without Media` as `.txt`) and share it to VaultQuest via Android/iOS Share Sheet.
- VaultQuest parses each line matching your pattern and imports new entries, skipping duplicates.
- **Pros:** Zero backend, works on Android & iOS.
- **Cons:** Manual trigger instead of real-time.

---

## 4. Message Parsing Format (Works for Both WhatsApp & Quick-Add)

Define a super fast shorthand grammar so logging takes 2 seconds:

| Input Example | Parsed Type | Amount | Category | Memo |
| --- | --- | --- | --- | --- |
| `450 food lunch` | Spending | `450` | Food | `lunch` |
| `-1200 transport train pass` | Spending | `1200` | Transport | `train pass` |
| `+50000 income salary` | Income | `50000` | Income | `salary` |
| `save 2000 emergency` | Saving / Asset | `2000` | Vault | `emergency` |

---

## 5. Recommended Path Forward

1. **Now:** Keep VaultQuest **100% local** (migrate `SharedPreferences` → SQLite `drift`/`sqflite` once the data model grows).
2. **Next:** Add **Google Sheets Sync** via a free Google Apps Script Web App so you can input daily funds in a Sheet and sync with one tap.
3. **Later (if you want WhatsApp):** Deploy a tiny free-tier **Cloudflare Worker or Supabase Edge Function** webhook connected to WhatsApp Cloud API—which can even write directly into the same database/Sheet VaultQuest already syncs from.
