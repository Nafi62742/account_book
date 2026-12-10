import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:vault_quest/data/network/api_exceptions.dart';
import 'package:vault_quest/data/network/base_api_services.dart';

class NetworkApiService extends BaseApiServices {
  static const Duration _timeout = Duration(seconds: 15);

  Map<String, String> _buildHeaders(Map<String, String>? headers) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      ...?headers,
    };
  }

  @override
  Future<dynamic> getGetApiResponse(
    String url, {
    Map<String, String>? headers,
  }) async {
    try {
      final response = await http
          .get(Uri.parse(url), headers: _buildHeaders(headers))
          .timeout(_timeout);
      return _parseResponse(response);
    } on SocketException {
      throw ApiExceptions('No internet connection', 'Network Error: ');
    } on TimeoutException {
      throw ApiExceptions('Request timed out', 'Timeout Error: ');
    }
  }

  @override
  Future<dynamic> getPostApiResponse(
    String url,
    dynamic data, {
    Map<String, String>? headers,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: _buildHeaders(headers),
            body: json.encode(data),
          )
          .timeout(_timeout);
      return _parseResponse(response);
    } on SocketException {
      throw ApiExceptions('No internet connection', 'Network Error: ');
    } on TimeoutException {
      throw ApiExceptions('Request timed out', 'Timeout Error: ');
    }
  }

  @override
  Future<dynamic> getPutApiResponse(
    String url,
    dynamic data, {
    Map<String, String>? headers,
  }) async {
    try {
      final response = await http
          .put(
            Uri.parse(url),
            headers: _buildHeaders(headers),
            body: json.encode(data),
          )
          .timeout(_timeout);
      return _parseResponse(response);
    } on SocketException {
      throw ApiExceptions('No internet connection', 'Network Error: ');
    } on TimeoutException {
      throw ApiExceptions('Request timed out', 'Timeout Error: ');
    }
  }

  @override
  Future<dynamic> getDeleteApiResponse(
    String url, {
    Map<String, String>? headers,
  }) async {
    try {
      final response = await http
          .delete(Uri.parse(url), headers: _buildHeaders(headers))
          .timeout(_timeout);
      return _parseResponse(response);
    } on SocketException {
      throw ApiExceptions('No internet connection', 'Network Error: ');
    } on TimeoutException {
      throw ApiExceptions('Request timed out', 'Timeout Error: ');
    }
  }

  dynamic _parseResponse(http.Response response) {
    switch (response.statusCode) {
      case 200:
      case 201:
        if (response.body.isEmpty) return null;
        return json.decode(response.body);
      case 400:
        throw ApiExceptions(response.body, 'Bad Request: ');
      case 401:
      case 403:
        throw ApiExceptions(response.body, 'Unauthorized: ');
      case 404:
        throw ApiExceptions(response.body, 'Not Found: ');
      default:
        throw ApiExceptions(
          'Status ${response.statusCode}: ${response.body}',
          'Server Error: ',
        );
    }
  }
}
