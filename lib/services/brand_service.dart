import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/brand.dart';

class BrandService {
  static const _timeout = Duration(seconds: 15);

  static Map<String, String> _headers({
    String? sessionCookie,
    bool jsonBody = false,
  }) {
    return {
      'Accept': 'application/json',
      if (jsonBody) 'Content-Type': 'application/json; charset=UTF-8',
      if (sessionCookie != null && sessionCookie.isNotEmpty)
        'Cookie': sessionCookie,
    };
  }

  /// `GET /api/brands/?q=...&brand_type=...`
  static Future<List<Brand>> fetchBrands({
    String? query,
    String? brandType,
    String? sessionCookie,
  }) async {
    final params = <String, String>{
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
      if (brandType != null && brandType.isNotEmpty) 'brand_type': brandType,
    };
    final uri = Uri.parse('$apiBase/api/brands/')
        .replace(queryParameters: params.isEmpty ? null : params);

    final res = await http
        .get(uri, headers: _headers(sessionCookie: sessionCookie))
        .timeout(_timeout);
    if (res.statusCode != 200) {
      throw Exception('Gagal memuat daftar brand (${res.statusCode})');
    }

    final body = jsonDecode(utf8.decode(res.bodyBytes));
    final list = body is Map ? body['results'] as List : body as List;
    return list.map((e) => Brand.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// `GET /api/brands/<id>/`
  static Future<Brand> fetchBrandDetail(int id, {String? sessionCookie}) async {
    final uri = Uri.parse('$apiBase/api/brands/$id/');
    final res = await http
        .get(uri, headers: _headers(sessionCookie: sessionCookie))
        .timeout(_timeout);
    if (res.statusCode != 200) {
      throw Exception('Gagal memuat detail brand (${res.statusCode})');
    }

    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    return Brand.fromJson(body);
  }

  /// `POST /api/brands/<id>/follow/`
  static Future<Brand> toggleFollow(
    int id, {
    required String sessionCookie,
  }) async {
    final uri = Uri.parse('$apiBase/api/brands/$id/follow/');
    final res = await http
        .post(uri, headers: _headers(sessionCookie: sessionCookie))
        .timeout(_timeout);

    if (res.statusCode == 401 || res.statusCode == 403) {
      throw Exception('Silakan login terlebih dahulu untuk mengikuti brand.');
    }
    if (res.statusCode != 200) {
      throw Exception('Gagal mengubah status follow (${res.statusCode})');
    }

    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    return Brand.fromJson(body);
  }

  /// `POST /api/brand-suggestions/`
  static Future<Brand> submitSuggestion({
    required String name,
    required String brandType,
    String? logoUrl,
    int retailPriceMin = 0,
    int retailPriceMax = 0,
    required String sessionCookie,
  }) async {
    final uri = Uri.parse('$apiBase/api/brand-suggestions/');
    final payload = {
      'name': name.trim(),
      'brand_type': brandType,
      if (logoUrl != null && logoUrl.trim().isNotEmpty)
        'logo_url': logoUrl.trim(),
      'retail_price_min': retailPriceMin,
      'retail_price_max': retailPriceMax,
    };

    final res = await http
        .post(
          uri,
          headers: _headers(sessionCookie: sessionCookie, jsonBody: true),
          body: jsonEncode(payload),
        )
        .timeout(_timeout);

    if (res.statusCode == 401 || res.statusCode == 403) {
      throw Exception('Silakan login terlebih dahulu untuk mengusulkan brand.');
    }
    if (res.statusCode != 201) {
      throw Exception('Gagal mengirim usulan brand (${res.statusCode})');
    }

    final body = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    return Brand.fromJson(body);
  }
}
