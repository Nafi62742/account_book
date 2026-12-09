import 'dart:io';

import '../../res/appUrl.dart';
import 'BaseApiServices.dart';
import 'package:http/http.dart' as http;

class NetworkApiService extends BaseApiServices{
  @override
  Future getGetApiResponse(String url) async {
    // TODO: implement getGetApiResponse
 try{
   http.Response response;
   response = await http.get(
       Uri.parse(url));
     }on SocketException{
   throw UnimplementedError();

   // throw FetchDataException();
     }



  }

  @override
  Future getPostApiResponse(String url) {
    // TODO: implement getPostApiResponse
    throw UnimplementedError();
  }
}
