import 'dart:convert';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class SmsApiService {
  SmsApiService({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      baseUrl = baseUrl ?? defaultBaseUrl;

  final http.Client _client;
  final String baseUrl;
  String? _token;

  static String get defaultBaseUrl {
    const configured = String.fromEnvironment(
      'SMS_API_BASE_URL',
      defaultValue: '',
    );
    if (configured.isNotEmpty) return configured;
    if (kIsWeb) {
      final uri = Uri.base;
      if (uri.host == 'localhost' || uri.host == '127.0.0.1') {
        return '${uri.scheme}://${uri.host}/sms-online/api';
      }
      return '${uri.scheme}://${uri.authority}/api';
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'https://sms-online.infinityfree.io/api';
    }
    return 'https://sms-online.infinityfree.io/api';
  }

  String? get token => _token;

  Future<bool> health() async {
    try {
      final response = await _client
          .get(
            Uri.parse('$baseUrl/mobile.php?action=health'),
            headers: const {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return false;
      }
      final payload = _decode(response);
      return payload['success'] == true &&
          payload['api'] == 'connected';
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
    required String role,
  }) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/mobile_auth.php'),
      headers: const {'Accept': 'application/json'},
      body: {
        'action': 'login',
        'username': username,
        'password': password,
        'role': role,
      },
    );
    final payload = _decode(response);
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        payload['success'] != true) {
      throw ApiException(
        _message(payload),
        statusCode: response.statusCode,
      );
    }
    _token = payload['token'] as String?;
    if (_token == null || _token!.isEmpty) {
      throw ApiException('API login did not return a bearer token.');
    }
    return payload;
  }

  Future<Map<String, dynamic>> dashboard() async {
    final response = await _authorizedGet('dashboard');
    final payload = _decode(response);
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        payload['success'] != true) {
      throw ApiException(
        _message(payload),
        statusCode: response.statusCode,
      );
    }
    return payload;
  }

  Future<Map<String, dynamic>> students() async {
    final response = await _authorizedGet('students');
    final payload = _decode(response);
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        payload['success'] != true) {
      throw ApiException(
        _message(payload),
        statusCode: response.statusCode,
      );
    }
    return payload;
  }

  Future<Map<String, dynamic>> classes() async {
    final response = await _authorizedGet('classes');
    final payload = _decode(response);
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        payload['success'] != true) {
      throw ApiException(
        _message(payload),
        statusCode: response.statusCode,
      );
    }
    return payload;
  }

  Future<Map<String, dynamic>> addStudent(Map<String, dynamic> data) async {
    final response = await _authorizedPost('add_student', data);
    final payload = _decode(response);
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        payload['success'] != true) {
      throw ApiException(
        _message(payload),
        statusCode: response.statusCode,
      );
    }
    return payload;
  }

  Future<Map<String, dynamic>> updateStudent(Map<String, dynamic> data) async {
    final response = await _authorizedPost('update_student', data);
    final payload = _decode(response);
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        payload['success'] != true) {
      throw ApiException(
        _message(payload),
        statusCode: response.statusCode,
      );
    }
    return payload;
  }

  Future<Map<String, dynamic>> deleteStudent({String? id, String? grNo}) async {
    final response = await _authorizedPost('delete_student', {
      if (id != null && id.isNotEmpty) 'id': id,
      if (grNo != null && grNo.isNotEmpty) 'gr_no': grNo,
    });
    final payload = _decode(response);
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        payload['success'] != true) {
      throw ApiException(
        _message(payload),
        statusCode: response.statusCode,
      );
    }
    return payload;
  }

  Future<void> logout() async {
    if (_token != null) {
      try {
        await _client.post(
          Uri.parse('$baseUrl/mobile_auth.php'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $_token',
          },
          body: {'action': 'logout'},
        );
      } catch (_) {
        // Local logout is still authoritative if the server is unreachable.
      }
    }
    _token = null;
  }

  Future<http.Response> _authorizedGet(String action) {
    if (_token == null) {
      throw ApiException('Not authenticated.');
    }
    return _client.get(
      Uri.parse('$baseUrl/mobile.php?action=$action'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $_token',
      },
    );
  }

  Future<http.Response> _authorizedPost(
    String action,
    Map<String, dynamic> body,
  ) {
    if (_token == null) {
      throw ApiException('Not authenticated.');
    }
    return _client.post(
      Uri.parse('$baseUrl/mobile.php?action=$action'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_token',
      },
      body: jsonEncode(body),
    );
  }

  Map<String, dynamic> _decode(http.Response response) {
    try {
      final payload = jsonDecode(response.body);
      if (payload is Map<String, dynamic>) return payload;
      if (payload is Map) return Map<String, dynamic>.from(payload);
    } catch (_) {}
    throw ApiException(
      'The PHP API returned an invalid response.',
      statusCode: response.statusCode,
    );
  }

  String _message(Map<String, dynamic> payload) {
    return (payload['message'] as String?)?.trim().isNotEmpty == true
        ? payload['message'] as String
        : 'The PHP API request failed.';
  }
}
