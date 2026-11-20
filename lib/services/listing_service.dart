import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';
import '../models/listing.dart';

class ListingService {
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
}