import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final int? statusCode;
  final String message;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiUserProfile {
  final String username;
  final String email;
  final String phoneNumber;
  final String roleKey;

  const ApiUserProfile({
    required this.username,
    required this.email,
    required this.phoneNumber,
    required this.roleKey,
  });

  factory ApiUserProfile.fromJson(Map<String, dynamic> response) {
    final nestedUser = response['user'];
    final profile =
        nestedUser is Map ? Map<String, dynamic>.from(nestedUser) : response;
    final backendRole = profile['role']?.toString().toUpperCase();
    final roleKey = switch (backendRole) {
      'USER' => 'users',
      'ORGANIZATION' => 'organization',
      'ADMIN' => 'admin',
      _ => throw const FormatException(
          'The server returned an unsupported account role.',
        ),
    };
    final username = profile['username']?.toString().trim() ?? '';
    final email = profile['email']?.toString().trim() ?? '';
    if (username.isEmpty || email.isEmpty) {
      throw const FormatException(
        'The server returned an incomplete user profile.',
      );
    }

    return ApiUserProfile(
      username: username,
      email: email,
      phoneNumber:
          (profile['phone_number'] ?? profile['phoneNumber'])?.toString() ?? '',
      roleKey: roleKey,
    );
  }
}

class ApiService {
  ApiService._();

  static final ApiService instance = ApiService._();

  static const String baseUrl = 'https://kalingabckend.onrender.com/api';

  String? _token;
  http.Client _client = http.Client();
  Future<void> Function()? onUnauthorized;

  @visibleForTesting
  void setClientForTesting(http.Client client) {
    _client.close();
    _client = client;
  }

  @visibleForTesting
  void resetClientForTesting() {
    _client.close();
    _client = http.Client();
    clearToken();
    onUnauthorized = null;
  }

  String? get token => _token;

  void setToken(String? token) {
    final cleanedToken = token?.trim();
    _token =
        (cleanedToken == null || cleanedToken.isEmpty) ? null : cleanedToken;
  }

  void clearToken() {
    _token = null;
  }

  Map<String, String> get _headers {
    final headers = _publicHeaders;
    final token = _token?.trim();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Token $token';
    }
    return headers;
  }

  Map<String, String> get _publicHeaders => <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _send(_client.post(
      Uri.parse('$baseUrl/login/'),
      headers: _publicHeaders,
      body: jsonEncode({
        'email': email.trim(),
        'password': password,
      }),
    ));

    final data = _decodeResponse(response);

    if (response.statusCode == 200) {
      final token = (data['token'] ?? data['key'])?.toString().trim();
      if (token == null || token.isEmpty) {
        throw const ApiException(
          'The server did not return an authentication token.',
          statusCode: 200,
        );
      }
      setToken(token);
      return data;
    }

    throw ApiException(
      _errorMessage(data, 'Login failed.'),
      statusCode: response.statusCode,
    );
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    String phoneNumber = '',
  }) async {
    final response = await _send(_client.post(
      Uri.parse('$baseUrl/register/'),
      headers: _publicHeaders,
      body: jsonEncode({
        'username': username.trim(),
        'email': email.trim(),
        'password': password,
        if (phoneNumber.trim().isNotEmpty) 'phone_number': phoneNumber.trim(),
      }),
    ));

    final data = _decodeResponse(response);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return data;
    }

    throw ApiException(
      _errorMessage(data, 'Registration failed.'),
      statusCode: response.statusCode,
    );
  }

  Future<Map<String, dynamic>> getProfile() async {
    final response = await _send(_client.get(
      Uri.parse('$baseUrl/me/'),
      headers: _headers,
    ));

    final data = _decodeResponse(response);

    if (response.statusCode == 200) {
      return data;
    }
    if (response.statusCode == 401) await onUnauthorized?.call();

    throw ApiException(
      _errorMessage(data, 'Unable to load profile.'),
      statusCode: response.statusCode,
    );
  }

  // GET all emergency reports.
  Future<List<dynamic>> getReports() async {
    final response = await _send(_client.get(
      Uri.parse('$baseUrl/reports/'),
      headers: _headers,
    ));

    final decoded = _decodeAnyResponse(response);

    if (response.statusCode == 200) {
      if (decoded is List) {
        return decoded;
      }

      if (decoded is Map) {
        final results = decoded['results'] ?? decoded['data'];

        if (results is List) {
          return results;
        }
      }

      throw const ApiException(
        'The server returned an unsupported reports response.',
        statusCode: 200,
      );
    }
    if (response.statusCode == 401) await onUnauthorized?.call();

    throw ApiException(
      _errorMessage(
        decoded is Map
            ? Map<String, dynamic>.from(decoded)
            : {'error': decoded.toString()},
        'Unable to load emergency reports.',
      ),
      statusCode: response.statusCode,
    );
  }

  Future<Map<String, dynamic>> getReport(int reportId) async {
    final response = await _send(_client.get(
      Uri.parse('$baseUrl/reports/$reportId/'),
      headers: _headers,
    ));
    final data = _decodeResponse(response);
    if (response.statusCode == 200) return data;
    if (response.statusCode == 401) await onUnauthorized?.call();
    throw ApiException(
      _errorMessage(data, 'Unable to load emergency report.'),
      statusCode: response.statusCode,
    );
  }

  // POST a new emergency report.
  Future<Map<String, dynamic>> createReport({
    required String incidentType,
    required String description,
    required String location,
    required String severity,
    double? latitude,
    double? longitude,
    String? imageUrl,
  }) async {
    final body = <String, dynamic>{
      'incident_type': incidentType,
      'description': description,
      'location': location,
      'severity': severity,
      'latitude': latitude,
      'longitude': longitude,
      'image_url': imageUrl,
    };

    final response = await _send(_client.post(
      Uri.parse('$baseUrl/reports/'),
      headers: _headers,
      body: jsonEncode(body),
    ));

    final data = _decodeResponse(response);

    if (response.statusCode == 201) {
      return data;
    }
    if (response.statusCode == 401) await onUnauthorized?.call();

    throw ApiException(
      _errorMessage(data, 'Unable to submit emergency report.'),
      statusCode: response.statusCode,
    );
  }

  // PATCH an existing emergency report.
  Future<Map<String, dynamic>> updateReport({
    required int reportId,
    String? status,
    int? assignedOrganization,
  }) async {
    final body = <String, dynamic>{};

    if (status != null) {
      body['status'] = status;
    }

    if (assignedOrganization != null) {
      body['assigned_organization'] = assignedOrganization;
    }

    if (body.isEmpty) {
      throw ArgumentError('No report changes were provided.');
    }

    final response = await _send(_client.patch(
      Uri.parse('$baseUrl/reports/$reportId/'),
      headers: _headers,
      body: jsonEncode(body),
    ));

    final data = _decodeResponse(response);

    if (response.statusCode == 200) {
      return data;
    }
    if (response.statusCode == 401) await onUnauthorized?.call();

    throw ApiException(
      _errorMessage(data, 'Unable to update emergency report.'),
      statusCode: response.statusCode,
    );
  }

  void logout() {
    clearToken();
  }

  Future<http.Response> _send(Future<http.Response> request) async {
    try {
      return await request.timeout(const Duration(seconds: 30));
    } on TimeoutException {
      throw const ApiException(
        'The server took too long to respond. Please try again.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Could not connect to the server. Check your internet connection and try again.',
      );
    }
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    final decoded = _decodeAnyResponse(response);

    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }

    return {'data': decoded};
  }

  dynamic _decodeAnyResponse(http.Response response) {
    if (response.body.trim().isEmpty) return <String, dynamic>{};
    try {
      return jsonDecode(response.body);
    } on FormatException {
      return {'detail': response.body};
    }
  }

  String _errorMessage(
    Map<String, dynamic> data,
    String fallback,
  ) {
    final detail = data['detail'] ?? data['error'];
    if (detail is List) {
      return detail.map((item) => item.toString()).join(' ');
    }
    if (detail != null) return detail.toString();

    final messages = <String>[];
    data.forEach((field, value) {
      if (value is List) {
        messages.add('$field: ${value.join(' ')}');
      } else if (value != null) {
        messages.add('$field: $value');
      }
    });
    return messages.isEmpty ? fallback : messages.join('\n');
  }
}
