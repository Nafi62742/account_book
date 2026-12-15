// import 'package:account_book/data/network/NetworkApiServices.dart';
// import 'package:account_book/models/country_code_model.dart';
// import 'package:account_book/res/app_urls.dart';
// import '../data/network/BaseApiServices.dart';

// class AuthRepository  {
//
//   BaseApiServices _apiServices = NetworkApiService();
//
//   Future<dynamic> loginApi(dynamic data) async {
//     try {
//       dynamic response =
//           await _apiServices.getPostApiResponse(AppUrl.loginEndPoint, data);
//       return response;
//     } catch (e) {
//       throw e;
//     }
//   }
//
//
//
//   Future<dynamic> logoutApi(String token,dynamic data) async {
//     try {
//       dynamic response = await _apiServices.getPostApiResponseWithBearer(
//           AppUrl.logoutEndPoint, token, data);
//       return response;
//     } catch (e) {
//       throw e;
//     }
//   }
//
//   Future<dynamic> checkUserApi(dynamic data) async {
//     try {
//       dynamic response =
//           await _apiServices.getPostApiResponse(AppUrl.checkUserEndPoint, data);
//       return response;
//     } catch (e) {
//       throw e;
//     }
//   }
//
//   Future<dynamic> signupApi(dynamic data) async {
//     try {
//       dynamic response =
//           await _apiServices.getPostApiResponse(AppUrl.signupEndPoint, data);
//       return response;
//     } catch (e) {
//       throw e;
//     }
//   }
//
//   Future<CountryCodeModel> getCountryCodeApi() async {
//     try {
//       dynamic response =
//           await _apiServices.getGetApiResponse(AppUrl.countryCodeEndPoint);
//       return response = CountryCodeModel.fromJson(response);
//     } catch (e) {
//       throw e;
//     }
//   }
// }