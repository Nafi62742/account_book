import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' show DetailedApiRequestError;
import 'package:vault_quest/data/local/local_database.dart';
import 'package:vault_quest/data/sync/google_auth.dart';
import 'package:vault_quest/data/sync/google_sheets_gateway.dart';
import 'package:vault_quest/data/sync/sheet_sync_engine.dart';

enum SheetSyncPhase { idle, working, error }

class SheetSyncStatus {
  final SheetSyncPhase phase;
  final String? message;

  const SheetSyncStatus(this.phase, [this.message]);

  bool get isWorking => phase == SheetSyncPhase.working;
}

/// Optional two-way sync of the signed-in player's transactions with a Google
/// Sheet in their Drive. Nothing here runs unless the player links a sheet,
/// so the app works fully offline without it.
class SheetSyncService {
  SheetSyncService._();
  static final SheetSyncService instance = SheetSyncService._();

  final ValueNotifier<SheetSyncStatus> status = ValueNotifier(
    const SheetSyncStatus(SheetSyncPhase.idle),
  );

  final GoogleAuth _auth = GoogleAuth();
  Timer? _debounce;
  bool _running = false;
  bool _runAgain = false;

  /// Whether this build and platform can use Google sign-in.
  bool get available => GoogleSyncConfig.isConfigured;

  bool get isLinked => LocalDatabase.instance.googleSheetId != null;

  /// Starts listening for local changes. Call once at startup.
  void attach() {
    LocalDatabase.instance.onLocalTransactionsChanged = scheduleSync;
  }

  /// Syncs a few seconds after the last local change, so quick edits go up
  /// together.
  void scheduleSync() {
    if (!available || !isLinked) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 3), () => unawaited(syncNow()));
  }

  /// Signs in to Google, finds or creates the player's sheet, links it and
  /// runs the first sync. Call from a button press.
  Future<void> connect() async {
    final db = LocalDatabase.instance;
    final user = db.currentUser;
    if (!available || user == null) return;
    _set(SheetSyncPhase.working, 'Connecting to Google…');
    try {
      final account = await _auth.signIn();
      final authorization = await _auth.authorize(account, interactive: true);
      if (authorization == null) {
        _set(SheetSyncPhase.error, 'Google didn\'t grant access to Drive.');
        return;
      }
      final client = _auth.httpClient(authorization);
      try {
        final sheetId = await GoogleSheetsGateway.findOrCreate(
          client,
          playerKey: user.email.trim().toLowerCase(),
          title: 'VaultQuest – ${user.fullName}',
        );
        await db.linkGoogleSheet(sheetId: sheetId, accountEmail: account.email);
      } finally {
        client.close();
      }
      await syncNow(account: account);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        _set(SheetSyncPhase.idle, 'Sign-in canceled.');
      } else {
        _set(SheetSyncPhase.error, _describeSignInError(e));
      }
    } catch (e) {
      _set(SheetSyncPhase.error, _describe(e));
    }
  }

  /// Syncs now if a sheet is linked. With [interactive] (a button press),
  /// Google may ask the player to sign in again.
  Future<SheetMergeResult?> syncNow({
    bool interactive = false,
    GoogleSignInAccount? account,
  }) async {
    final db = LocalDatabase.instance;
    final sheetId = db.googleSheetId;
    final email = db.currentUser?.email;
    if (!available || sheetId == null || email == null) return null;
    if (_running) {
      _runAgain = true;
      return null;
    }
    _running = true;
    _set(SheetSyncPhase.working, 'Syncing…');
    try {
      account ??= interactive
          ? await _auth.signIn()
          : await _auth.signInSilently();
      for (var attempt = 0; attempt < 2; attempt++) {
        final authorization = await _auth.authorize(
          account,
          interactive: interactive,
        );
        if (authorization == null) {
          _set(SheetSyncPhase.error, 'Sign in to Google again: tap Sync now.');
          return null;
        }
        final client = _auth.httpClient(authorization);
        try {
          final result = await syncWithGateway(
            GoogleSheetsGateway(client, sheetId),
            email,
          );
          _set(SheetSyncPhase.idle, _summary(result));
          return result;
        } on DetailedApiRequestError catch (e) {
          if (e.status == 401 && attempt == 0) {
            await _auth.discardToken(account, authorization);
            continue; // expired token: try once more with a fresh one
          }
          rethrow;
        } finally {
          client.close();
        }
      }
      return null;
    } on GoogleSignInException catch (e) {
      _set(
        SheetSyncPhase.error,
        e.code == GoogleSignInExceptionCode.canceled
            ? 'Sign-in canceled.'
            : _describeSignInError(e),
      );
      return null;
    } catch (e) {
      _set(SheetSyncPhase.error, _describe(e));
      return null;
    } finally {
      _running = false;
      if (_runAgain) {
        _runAgain = false;
        scheduleSync();
      }
    }
  }

  /// Unlinks the sheet and signs out of Google. The sheet stays in Drive.
  Future<void> disconnect() async {
    _debounce?.cancel();
    await LocalDatabase.instance.unlinkGoogleSheet();
    try {
      await _auth.signOut();
    } catch (_) {
      // Already signed out, or sign-in was never set up.
    }
    _set(SheetSyncPhase.idle);
  }

  /// One sync round against [gateway]: read the sheet, merge, write the sheet
  /// if needed, then save the merged entries. Independent of Google sign-in
  /// so it can be tested with a fake gateway.
  static Future<SheetMergeResult> syncWithGateway(
    SheetGateway gateway,
    String email,
  ) async {
    final db = LocalDatabase.instance;
    final snapshot = db.transactionsForSync();
    final rows = await gateway.readRows();
    final result = SheetSyncEngine.merge(
      local: snapshot,
      sheetRows: rows,
      email: email,
    );
    if (result.sheetNeedsWrite) {
      await gateway.writeRows(result.sheetRows, previousRowCount: rows.length);
    }
    await db.applySheetMerge(email: email, snapshot: snapshot, result: result);
    return result;
  }

  void _set(SheetSyncPhase phase, [String? message]) {
    status.value = SheetSyncStatus(phase, message);
  }

  static String _summary(SheetMergeResult r) {
    final parts = <String>[
      if (r.pulled > 0) '${r.pulled} from sheet',
      if (r.pushed > 0) '${r.pushed} to sheet',
      if (r.removedLocally > 0) '${r.removedLocally} removed',
    ];
    final base = parts.isEmpty ? 'Up to date' : 'Synced: ${parts.join(', ')}';
    if (r.unreadableRows == 0) return base;
    final rows = r.unreadableRows == 1 ? 'row' : 'rows';
    return '$base. ${r.unreadableRows} sheet $rows skipped '
        '(check the Date and Amount).';
  }

  static String _describeSignInError(GoogleSignInException e) {
    switch (e.code) {
      case GoogleSignInExceptionCode.clientConfigurationError:
      case GoogleSignInExceptionCode.providerConfigurationError:
        return 'Google sign-in is misconfigured for this build '
            '(${e.description ?? e.code.name}).';
      default:
        return 'Google sign-in failed: ${e.description ?? e.code.name}';
    }
  }

  static String _describe(Object e) {
    if (e is DetailedApiRequestError) {
      if (e.status == 404) {
        return 'The VaultQuest sheet can\'t be found. It may have been '
            'deleted: disconnect and connect again to create a new one.';
      }
      if (e.status == 400) {
        return 'The sheet\'s "Transactions" tab is missing or renamed: '
            'disconnect and connect again to repair it.';
      }
      return 'Google returned an error (${e.status}): ${e.message}';
    }
    return 'Sync failed: $e';
  }
}
