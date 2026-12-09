import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/profile.dart';
import 'client_stub.dart' if (dart.library.js_interop) 'client_web.dart';

class ApiException implements Exception {
  ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Session login against the Django mobile API (accounts/api/...).
/// Pass [client] to fake the server in tests.
class AuthService extends ChangeNotifier {
  AuthService({http.Client? client}) : _client = client ?? createClient();

  final http.Client _client;
  String? _cookie; // non-web platforms keep the session cookie by hand
  String? get sessionCookie => _cookie;

  UserProfile? profile;
  List<FavoriteBrand> brands = [];
  bool restoring = false;

  bool get loggedIn => profile != null;
  String? get sessionCookie => _cookie;

  Uri _uri(String path) => Uri.parse('$apiBase/api/$path');

  Future<dynamic> _send(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final req = http.Request(method, _uri(path));
    req.headers['Accept'] = 'application/json';
    if (body != null) {
      req.headers['Content-Type'] = 'application/json';
      req.body = jsonEncode(body);
    }
    if (!kIsWeb && _cookie != null) req.headers['Cookie'] = _cookie!;

    final http.Response res;
    try {
      res = await http.Response.fromStream(
        await _client.send(req).timeout(const Duration(seconds: 15)),
      );
    } on Exception {
      throw ApiException('Tidak bisa terhubung ke server.');
    }

    final setCookie = res.headers['set-cookie'];
    if (setCookie != null) {
      final m = RegExp(r'sessionid=([^;,\s]*)').firstMatch(setCookie);
      if (m != null)
        _cookie = m.group(1)!.isEmpty ? null : 'sessionid=${m.group(1)}';
    }

    dynamic data;
    if (res.bodyBytes.isNotEmpty) {
      try {
        data = jsonDecode(utf8.decode(res.bodyBytes));
      } on FormatException {
        data = null;
      }
    }
    if (res.statusCode >= 400)
      throw ApiException(_errorMessage(data, res.statusCode));
    return data;
  }

  /// DRF returns {"detail": ...} or {"field": ["msg"]}; flatten to one readable string.
  static String _errorMessage(dynamic data, int status) {
    if (data is Map) {
      if (data['detail'] is String) return data['detail'] as String;
      final parts = <String>[];
      data.forEach((_, v) {
        if (v is List) {
          parts.addAll(v.map((e) => e.toString()));
        } else if (v != null) {
          parts.add(v.toString());
        }
      });
      if (parts.isNotEmpty) return parts.join('\n');
    }
    return status == 401 || status == 403
        ? 'Silakan login terlebih dahulu.'
        : 'Terjadi kesalahan ($status).';
  }

  /// Called at startup: the browser may still hold a valid session.
  Future<void> restore() async {
    restoring = true;
    notifyListeners();
    try {
      await _loadAll();
    } on ApiException {
      profile = null;
    }
    restoring = false;
    notifyListeners();
  }

  Future<void> _loadAll() async {
    final p = await _send('GET', 'profile/');
    final b = await _send('GET', 'profile/brands/') as List;
    profile = UserProfile.fromJson(p as Map<String, dynamic>);
    brands = b
        .map((e) => FavoriteBrand.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> login(String email, String password) async {
    await _send('POST', 'auth/login/', {
      'email': email.trim(),
      'password': password,
    });
    await _loadAll();
    notifyListeners();
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String role,
    required String password,
  }) async {
    await _send('POST', 'auth/register/', {
      'full_name': fullName.trim(),
      'email': email.trim(),
      'role': role,
      'password': password,
    });
    await login(email, password);
  }

  Future<void> logout() async {
    try {
      await _send('POST', 'auth/logout/');
    } on ApiException {
      // Session already gone on the server; clear locally either way.
    }
    _cookie = null;
    profile = null;
    brands = [];
    notifyListeners();
  }

  Future<void> updateProfile(Map<String, dynamic> fields) async {
    final data = await _send('PATCH', 'profile/', fields);
    profile = UserProfile.fromJson(data as Map<String, dynamic>);
    notifyListeners();
  }

  Future<void> addBrand(String brand) async {
    final data = await _send('POST', 'profile/brands/', {'brand': brand});
    brands = [...brands, FavoriteBrand.fromJson(data as Map<String, dynamic>)]
      ..sort((a, b) => a.brand.compareTo(b.brand));
    notifyListeners();
  }

  Future<void> removeBrand(FavoriteBrand brand) async {
    await _send('DELETE', 'profile/brands/${brand.id}/');
    brands = brands.where((b) => b.id != brand.id).toList();
    notifyListeners();
  }
}
