import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/listing.dart';
import 'auth_service.dart';
import 'client_stub.dart' if (dart.library.js_interop) 'client_web.dart';
import 'dart:typed_data';

class ListingService {
  ListingService(this.auth, {http.Client? client})
      : _client = client ?? createClient();

  final AuthService auth;
  final http.Client _client;

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$apiBase/lapak/api/$path').replace(queryParameters: query);

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
    Uint8List? photo,
    String? photoName,
  }) async {
    final http.BaseRequest req;
    if (photo != null) {
      final m = http.MultipartRequest(method, _uri(path, query));
      body?.forEach((k, v) {
        if (v != null) m.fields[k] = v.toString();
      });
      m.files.add(http.MultipartFile.fromBytes(
        'photo',
        photo,
        filename: photoName ?? 'photo.jpg',
      ));
      req = m;
    } else {
      final r = http.Request(method, _uri(path, query));
      if (body != null) {
        r.headers['Content-Type'] = 'application/json';
        r.body = jsonEncode(body);
      }
      req = r;
    }
    req.headers['Accept'] = 'application/json';
    final cookie = auth.sessionCookie;
    if (!kIsWeb && cookie != null) req.headers['Cookie'] = cookie;

    final http.Response res;
    try {
      res = await http.Response.fromStream(
        await _client.send(req).timeout(const Duration(seconds: 30)),
      );
    } on Exception {
      throw ApiException('Tidak bisa terhubung ke server.');
    }

    dynamic data;
    if (res.bodyBytes.isNotEmpty) {
      try {
        data = jsonDecode(utf8.decode(res.bodyBytes));
      } on FormatException {
        data = null;
      }
    }
    if (res.statusCode >= 400) throw ApiException(_message(data, res.statusCode));
    return data;
  }

  static String _message(dynamic data, int status) {
    if (data is Map) {
      if (data['detail'] is String) return data['detail'] as String;
      final parts = <String>[];
      data.forEach((k, v) {
        parts.add('$k: ${v is List ? v.join(', ') : v}');
      });
      if (parts.isNotEmpty) return parts.join('\n');
    }
    return status == 401 || status == 403
        ? 'Silakan login terlebih dahulu.'
        : 'Terjadi kesalahan ($status).';
  }

  List<Listing> _toListings(dynamic body) {
    final list = body is Map ? body['results'] as List : body as List;
    return list
        .map((e) => Listing.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<List<Listing>> fetchListings({String? status}) async {
    final uri = Uri.parse('$apiBase/lapak/api/listings/').replace(
      queryParameters: {if (status != null) 'status': status},
    );
    final res = await http.get(uri).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('Gagal memuat lapak (${res.statusCode})');
    }
    final body = jsonDecode(utf8.decode(res.bodyBytes));
    final list = body is Map ? body['results'] as List : body as List;
    return list
        .map((e) => Listing.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Items still available in the public catalog.
  static Future<List<Listing>> fetchCatalog() async {
    final res = await http
        .get(Uri.parse('$apiBase/katalog/api/items/'))
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('Gagal memuat katalog (${res.statusCode})');
    }
    return (jsonDecode(utf8.decode(res.bodyBytes)) as List)
        .map((e) => Listing.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Listing>> list({String? status}) async => _toListings(
        await _send('GET', 'listings/',
            query: {'status': ?status}),
      );

  Future<List<Listing>> fetchMine() async =>
      _toListings(await _send('GET', 'listings/mine/'));

  Future<Map<String, dynamic>> fetchOptions() async =>
      (await _send('GET', 'options/')) as Map<String, dynamic>;

  Future<void> create(Map<String, dynamic> body,
          {Uint8List? photo, String? photoName}) =>
      _send('POST', 'listings/', body: body, photo: photo, photoName: photoName);

  Future<void> update(int id, Map<String, dynamic> body,
          {Uint8List? photo, String? photoName}) =>
      _send('PATCH', 'listings/$id/',
          body: body, photo: photo, photoName: photoName);

  Future<void> delete(int id) => _send('DELETE', 'listings/$id/');

  Future<void> setStatus(int id, String status) =>
      _send('POST', 'listings/$id/status/', body: {'status': status});
}