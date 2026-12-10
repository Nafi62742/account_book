import 'package:vault_quest/data/network/base_api_services.dart';
import 'package:vault_quest/data/network/network_api_service.dart';
import 'package:vault_quest/core/constants/app_url.dart';

/// Repository for remote authentication APIs.
///
/// Currently dormant while the app runs against [LocalDatabase]; configure
/// [AppUrl.baseUrl] to switch auth calls to a hosted backend or free-tier
/// database API (e.g. Supabase).
class AuthRepository {
  AuthRepository({BaseApiServices? apiServices})
      : _apiServices = apiServices ?? NetworkApiService();

  final BaseApiServices _apiServices;

  Future<dynamic> loginApi(Map<String, dynamic> data) async {
    return _apiServices.getPostApiResponse(AppUrl.loginEndPoint, data);
  }

  Future<dynamic> signupApi(Map<String, dynamic> data) async {
    return _apiServices.getPostApiResponse(AppUrl.signupEndPoint, data);
  }

  Future<dynamic> logoutApi(String token, Map<String, dynamic> data) async {
    return _apiServices.getPostApiResponse(
      AppUrl.logoutEndPoint,
      data,
      headers: {'Authorization': 'Bearer $token'},
    );
  }
}
