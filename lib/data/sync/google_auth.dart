import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;

/// Build-time Google sign-in settings, passed with `--dart-define` (or
/// `--dart-define-from-file=config/google.json`). Builds without them run
/// normally; only the Google Sheet sync option is unavailable.
class GoogleSyncConfig {
  GoogleSyncConfig._();

  /// OAuth client ID of type "Web application". Required on Android.
  static const String serverClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  /// OAuth client ID of type "iOS". Required on iOS.
  static const String iosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );

  static bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static bool get _isIOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  static bool get platformSupported => _isAndroid || _isIOS;

  static bool get isConfigured =>
      (_isAndroid && serverClientId.isNotEmpty) ||
      (_isIOS && iosClientId.isNotEmpty);

  /// Why sync can't be used in this build, or null if it can.
  static String? get unavailableReason {
    if (!platformSupported) {
      return 'Google Sheet sync is available on Android and iOS.';
    }
    if (!isConfigured) {
      return 'Google sign-in isn\'t set up in this build. '
          'See docs/guides/google-sheets-sync.md.';
    }
    return null;
  }
}

/// Thin wrapper around `google_sign_in` for the Sheets sync.
class GoogleAuth {
  /// Access only to files this app created: no Google review needed and no
  /// access to the rest of the player's Drive.
  static const List<String> scopes = [drive.DriveApi.driveFileScope];

  Future<void>? _init;

  Future<void> _ensureInitialized() =>
      _init ??= GoogleSignIn.instance.initialize(
        clientId: defaultTargetPlatform == TargetPlatform.iOS
            ? GoogleSyncConfig.iosClientId
            : null,
        serverClientId: defaultTargetPlatform == TargetPlatform.android
            ? GoogleSyncConfig.serverClientId
            : null,
      );

  /// Shows Google's sign-in UI. Must be called from a button press.
  Future<GoogleSignInAccount> signIn() async {
    await _ensureInitialized();
    return GoogleSignIn.instance.authenticate(scopeHint: scopes);
  }

  /// Signs in again without UI if possible (returns null otherwise).
  Future<GoogleSignInAccount?> signInSilently() async {
    await _ensureInitialized();
    return await GoogleSignIn.instance.attemptLightweightAuthentication();
  }

  /// Access token for [scopes]. With [interactive], asks the player for
  /// permission if needed (only from a button press); otherwise returns null
  /// when permission would require UI.
  Future<GoogleSignInClientAuthorization?> authorize(
    GoogleSignInAccount? account, {
    required bool interactive,
  }) async {
    await _ensureInitialized();
    final client =
        account?.authorizationClient ??
        GoogleSignIn.instance.authorizationClient;
    final existing = await client.authorizationForScopes(scopes);
    if (existing != null || !interactive) return existing;
    return client.authorizeScopes(scopes);
  }

  /// Forgets an access token Google rejected, so the next [authorize] call
  /// fetches a fresh one.
  Future<void> discardToken(
    GoogleSignInAccount? account,
    GoogleSignInClientAuthorization authorization,
  ) async {
    final client =
        account?.authorizationClient ??
        GoogleSignIn.instance.authorizationClient;
    await client.clearAuthorizationToken(
      accessToken: authorization.accessToken,
    );
  }

  http.Client httpClient(GoogleSignInClientAuthorization authorization) =>
      authorization.authClient(scopes: scopes);

  Future<void> signOut() async {
    await _ensureInitialized();
    await GoogleSignIn.instance.signOut();
  }
}
