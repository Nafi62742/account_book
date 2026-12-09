/// Central API endpoint configuration for VaultQuest.
///
/// Populate [baseUrl] when connecting a hosted free-tier backend (e.g. Supabase,
/// Cloudflare Workers, or a custom REST API), and [googleSheetWebAppUrl] when
/// connecting your Google Sheet Apps Script endpoint.
class AppUrl {
  AppUrl._();

  static const String baseUrl = '';
  static const String googleSheetWebAppUrl = '';

  static const String loginEndPoint = '$baseUrl/auth/login';
  static const String signupEndPoint = '$baseUrl/auth/signup';
  static const String logoutEndPoint = '$baseUrl/auth/logout';

  static const String transactionsEndPoint = '$baseUrl/transactions';
  static const String profileEndPoint = '$baseUrl/profile';
}
