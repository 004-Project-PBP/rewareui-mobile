import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../models/titik_cod.dart';
import '../models/transaksi_cod.dart';
import '../models/ulasan.dart';

class TransaksiService {
  static String get baseUrl => '$apiBase/transaksi/api';

  static String _extractError(http.Response res) {
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map) {
        if (decoded['detail'] != null) return decoded['detail'].toString();
        final msgs = <String>[];
        decoded.forEach((_, v) {
          if (v is List) {
            msgs.addAll(v.map((e) => e.toString()));
          } else if (v != null) {
            msgs.add(v.toString());
          }
        });
        if (msgs.isNotEmpty) return msgs.join('\n');
      }
    } catch (_) {}
    return 'Request gagal (${res.statusCode})';
  }

  static Future<List<TitikCod>> fetchTitikCod() async {
    final response = await http.get(Uri.parse('$baseUrl/titik-cod/'));
    if (response.statusCode == 200) {
      return titikCodFromJson(response.body);
    }
    throw Exception('Failed to load Titik COD (${response.statusCode})');
  }

  static Future<List<TransaksiCod>> fetchTransaksi() async {
    final response = await http.get(Uri.parse('$baseUrl/transaksi/'));
    if (response.statusCode == 200) {
      return transaksiCodFromJson(response.body);
    }
    throw Exception('Failed to load Transaksi (${response.statusCode})');
  }

  static Future<bool> createTitikCod(TitikCod titik) async {
    final response = await http.post(
      Uri.parse('$baseUrl/titik-cod/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(titik.toJson()),
    );
    if (response.statusCode == 201) return true;
    throw Exception(_extractError(response));
  }

  static Future<bool> createTransaksi(TransaksiCod transaksi) async {
    final response = await http.post(
      Uri.parse('$baseUrl/transaksi/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(transaksi.toJson()),
    );
    if (response.statusCode == 201) return true;
    throw Exception(_extractError(response));
  }

  static Future<bool> createUlasan(Ulasan ulasan) async {
    final response = await http.post(
      Uri.parse('$baseUrl/ulasan/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(ulasan.toJson()),
    );
    if (response.statusCode == 201) return true;
    throw Exception(_extractError(response));
  }

  static Future<List<Ulasan>> fetchUlasan({String? transaksiId}) async {
    final uri = transaksiId != null && transaksiId.isNotEmpty
        ? Uri.parse('$baseUrl/ulasan/?transaksi=$transaksiId')
        : Uri.parse('$baseUrl/ulasan/');

    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Failed to load ulasan (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body);
    final List<dynamic> rawList = decoded is List
        ? decoded
        : (decoded['results'] as List<dynamic>? ?? []);

    return rawList
        .map((item) => Ulasan.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<bool> updateStatus(
    String transaksiId,
    String newStatus, {
    String? alasanBatal,
  }) async {
    final uri = Uri.parse('$baseUrl/transaksi/$transaksiId/');
    final body = <String, dynamic>{'status': newStatus};
    if (alasanBatal != null && alasanBatal.isNotEmpty) {
      body['alasan_batal'] = alasanBatal;
    }

    final response = await http.patch(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    if (response.statusCode == 200) return true;
    throw Exception(_extractError(response));
  }
}