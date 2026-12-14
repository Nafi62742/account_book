# Google Sheets Sync for VaultQuest

VaultQuest can keep a copy of your transactions in a Google Sheet in your own Google Drive, in both directions:

- entries you **add, edit or delete in the app** are written to the sheet, and
- rows you **add, edit or delete in the sheet** show up in the app on its next sync.

Sync is **optional**. Without it, VaultQuest works exactly as before: fully local and offline, with no Google account. You don't need to publish the app on the Google Play Store either; sign-in works in builds you run or install yourself.

> **Platforms:** Android and iOS. On desktop and web the Profile screen says sync isn't available.

---

## How It Works

- In the app, go to **Profile → Google Sheet sync → Connect Google account**. VaultQuest creates a spreadsheet called **"VaultQuest – <your name>"** in your Drive, with a **Transactions** tab.
- The app may only open files it created itself (Google's `drive.file` permission). It can't see anything else in your Drive.
- Each sync reads the whole tab, compares it with the app, and writes back what changed:
  - **New row typed in the sheet** → added to the app; the row gets an ID.
  - **Row edited in the sheet** → the app's entry is updated.
  - **Row deleted in the sheet** → the entry is removed from the app.
  - **Entry added, edited or deleted in the app** → the sheet is updated.
  - **The same entry changed in both places since the last sync** → the app's version wins.
- Sync runs when the app starts, when it comes back to the foreground, a few seconds after you change an entry, and when you tap **Sync now**.
- **Only transactions sync.** Daily budget, currency, quests and points stay on the phone; points are recalculated from your transactions.

---

## Part 1: Google Cloud Setup (once, about 15 minutes)

Google only lets an app sign people in if it's registered in a Google Cloud project. This is free and has nothing to do with the Play Store.

### 1. Create a project and turn on the APIs

1. Open [console.cloud.google.com](https://console.cloud.google.com), sign in, and create a project (for example `VaultQuest`).
2. Go to **APIs & Services → Library** and enable:
   - **Google Sheets API**
   - **Google Drive API**

### 2. Set up the consent screen

Go to **Google Auth Platform** (also listed as **APIs & Services → OAuth consent screen**):

1. **Branding:** app name `VaultQuest` and your email as the support and developer contact.
2. **Audience:** user type **External**.
3. **Data access → Add or remove scopes:** add `https://www.googleapis.com/auth/drive.file` ("See, edit, create, and delete only the specific Google Drive files you use with this app"). This permission is not "sensitive", so Google doesn't review the app.
4. **Audience → Publishing status:** choose **Publish app** ("In production").
   - You can stay in **Testing** instead and add your Google account under **Test users**, but Google may then ask you to sign in again about once a week.
   - "Publishing" here only makes the sign-in screen available; it doesn't put the app in any store.

### 3. Create the client IDs

Go to **Clients** (or **APIs & Services → Credentials → Create credentials → OAuth client ID**) and create:

| Client type | Settings | You need |
| --- | --- | --- |
| **Web application** | Any name; no URLs needed | Its **Client ID** → `GOOGLE_SERVER_CLIENT_ID`. Android sign-in requires it even though VaultQuest has no server. |
| **Android** | Package name `com.vaultquest.app`, plus the **SHA-1** below | Nothing to copy; it just has to exist |
| **iOS** (only if you use iOS) | Bundle ID `com.vaultquest.app` | Its **Client ID** → `GOOGLE_IOS_CLIENT_ID`, and its **iOS URL scheme** |

**Getting the Android SHA-1.** Both debug and release builds of this project are signed with your computer's debug key, so one fingerprint covers both:

```bash
keytool -list -v -keystore ~/.android/debug.keystore \
  -alias androiddebugkey -storepass android -keypass android | grep SHA1
```

Each computer has its own debug key. If you build on another computer, add a second Android client with that computer's SHA-1. If you later sign releases with your own key, or with Play App Signing, add that key's SHA-1 too.

---

## Part 2: Give the App Its Client IDs

The IDs are passed in when you build, so they never need to be in the code. Client IDs aren't secret, but the real file is still kept out of git (`config/google.json` is in `.gitignore`).

1. Copy the template and fill in your IDs:

   ```bash
   cp config/google.example.json config/google.json
   ```

   ```json
   {
     "GOOGLE_SERVER_CLIENT_ID": "<web client ID>.apps.googleusercontent.com",
     "GOOGLE_IOS_CLIENT_ID": "<iOS client ID>.apps.googleusercontent.com"
   }
   ```

2. Run or build with the file:

   ```bash
   flutter run --dart-define-from-file=config/google.json
   flutter build apk --release --dart-define-from-file=config/google.json
   ```

   In VS Code you can add it to `.vscode/launch.json`:

   ```json
   { "name": "VaultQuest (Google sync)", "request": "launch", "type": "dart",
     "args": ["--dart-define-from-file=config/google.json"] }
   ```

3. **iOS only:** add the iOS URL scheme (the iOS client ID reversed, as shown in the Cloud console) to `ios/Runner/Info.plist`, inside the top-level `<dict>`:

   ```xml
   <key>CFBundleURLTypes</key>
   <array>
     <dict>
       <key>CFBundleTypeRole</key>
       <string>Editor</string>
       <key>CFBundleURLSchemes</key>
       <array>
         <string>com.googleusercontent.apps.YOUR-IOS-CLIENT-ID</string>
       </array>
     </dict>
   </array>
   ```

A build made **without** `--dart-define-from-file` runs normally. The Google Sheet card on the Profile screen just says sign-in isn't set up.

---

## Part 3: Connect and Use the Sheet

1. In the app, open **Profile → Google Sheet sync → Connect Google account**.
2. Pick your Google account and allow access to "files you use with this app".
3. The first sync creates the sheet and uploads all your entries. Tap **Copy sheet link** to open it in a browser, or find it in Google Drive.

### Columns

| Column | What to put there |
| --- | --- |
| **ID** | Leave empty for new rows; the app fills it in on the next sync. Don't change it afterwards. |
| **Date** | `yyyy-MM-dd`, e.g. `2026-12-14`. The column is plain text so what you type stays as typed. Dates picked with the date picker also work. |
| **Type** | `Income`, `Spending` or `Vault Save` (unknown values count as Spending) |
| **Category** | `Food`, `Transport`, `Medicine`, `Movie`, `Travel expenses`, `Shopping`, `Bills & Rent`, `Vault Savings` (unknown values count as Food) |
| **Amount** | A positive number |
| **Memo** | Optional |
| **Updated At** | Filled in by the app; informational |

### Rules for the Transactions tab

- **To delete an entry, delete the whole row.**
- **Don't rename the tab or reorder its columns.** For your own notes, formulas or charts, use a separate tab; the app only touches **Transactions**.
- The app rewrites this tab when it syncs, so anything you add in columns after **Updated At** can end up next to the wrong row.
- Rows with a date or amount the app can't read are left in the sheet untouched and reported as "skipped" in the Profile card. Fix them and sync again.
- Avoid typing in the sheet at the exact moment the app is syncing (it takes a second or two). An edit made during that moment can be overwritten.

### Using a second phone

Sign in to VaultQuest with the same player on the other phone and connect the same Google account. The app finds the existing sheet instead of creating a new one, and both phones stay in step through it.

### Disconnecting

**Profile → Google Sheet sync → Disconnect** stops syncing and signs out of Google. Your entries stay in the app and the sheet stays in your Drive. Connecting again later re-links the same sheet.

---

## Troubleshooting

| Symptom | Cause / fix |
| --- | --- |
| "Google sign-in isn't set up in this build" | The app was built without `--dart-define-from-file=config/google.json` (Part 2). |
| **Android:** sign-in closes right after picking an account, or says "canceled" | The Android client doesn't match: check the package name `com.vaultquest.app` and the SHA-1 of the computer that built the app. Also check `GOOGLE_SERVER_CLIENT_ID` is the **Web application** client ID. |
| "Google sign-in is misconfigured" | A client ID is wrong or from another project. Recheck Part 1, step 3. |
| "Access blocked" / "app is being tested" | The consent screen is in **Testing** and your account isn't a test user. Add it, or publish the app (Part 1, step 2). |
| **iOS:** the app closes when you tap Connect | The URL scheme is missing from `Info.plist` (Part 2, step 3). |
| "Sign in to Google again" | Google needs you to confirm access again: tap **Sync now**. |
| "The VaultQuest sheet can't be found" | The sheet was deleted or trashed. Disconnect and connect again to create a new one; your app entries are uploaded to it. |
| "Transactions tab is missing or renamed" | Rename the tab back to `Transactions`, or disconnect and connect again. |
| Rows "skipped" | Fix the **Date** (`yyyy-MM-dd`) or **Amount** (number above 0) in those rows. |

---

## For Developers

| File | Role |
| --- | --- |
| `lib/data/sync/sheet_sync_engine.dart` | Pure merge between app entries and sheet rows (all the rules above) |
| `lib/data/sync/google_sheets_gateway.dart` | Sheets/Drive API calls: find or create the sheet, read rows, write rows |
| `lib/data/sync/google_auth.dart` | `google_sign_in` wrapper and the build-time client ID settings |
| `lib/data/sync/sheet_sync_service.dart` | Connect, sync, auto-sync scheduling and status messages |
| `lib/features/profile/widgets/google_sheet_sync_card.dart` | The Profile screen card |
| `lib/data/local/local_database.dart` | Sync fields on entries, the sheet link per player, applying a merge safely |

Each transaction carries a permanent `syncId` (UUID), `updatedAt`, a `dirty` flag (changed since the last sync), a `deleted` flag (deleted in the app, waiting for the sheet), and `syncedHash`, a fingerprint of its content at the last sync. The fingerprint is how edits made by hand in the sheet are detected.

Tests: `test/sheet_sync_engine_test.dart` covers the merge rules, and `test/sheet_sync_flow_test.dart` runs full sync rounds against an in-memory sheet. Those cover two devices sharing a sheet, deletes in both directions, and edits made while a sync is running.

## Related Docs

- [Data & Sync Strategy](../architecture/data-and-sync.md)
- [Development Plan](../plan/plan.md)
