// lib/core/auth_service.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'constants.dart';

class AuthService {
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppConstants.tokenKey);
  }

  static Future<String?> login() async {
    try {
      final res = await http.post(
        Uri.parse(AppConstants.authUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'identifier': AppConstants.authIdentifier,
          'password': AppConstants.authPassword,
          'userType': AppConstants.authUserType,
        }),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final token = data['token'] ??
            data['access'] ??
            data['accessToken'] ??
            data?['data']?['token'];
        if (token != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(AppConstants.tokenKey, token.toString());
          return token.toString();
        }
      }
      debugPrint('[Auth] login failed: ${res.statusCode} ${res.body}');
      return null;
    } catch (e) {
      debugPrint('[Auth] error: $e');
      return null;
    }
  }

  static Future<String?> getOrFetchToken() async {
    final stored = await getToken();
    if (stored != null && stored.isNotEmpty) return stored;
    return login();
  }
}
