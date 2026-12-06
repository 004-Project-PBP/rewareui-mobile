import 'dart:convert';

List<Ulasan> ulasanFromJson(String str) =>
    List<Ulasan>.from(json.decode(str).map((x) => Ulasan.fromJson(x)));

String ulasanToJson(List<Ulasan> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Ulasan {
  final String id;
  final String transaksi;
  final int reviewer;
  final int reviewee;
  final int rating;
  final String komentar;
  final DateTime createdAt;
  final DateTime updatedAt;

  Ulasan({
    required this.id,
    required this.transaksi,
    required this.reviewer,
    required this.reviewee,
    required this.rating,
    required this.komentar,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Ulasan.fromJson(Map<String, dynamic> json) => Ulasan(
        id: json["id"],
        transaksi: json["transaksi"],
        reviewer: json["reviewer"],
        reviewee: json["reviewee"],
        rating: json["rating"],
        komentar: json["komentar"] ?? "",
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "transaksi": transaksi,
        "reviewer": reviewer,
        "reviewee": reviewee,
        "rating": rating,
        "komentar": komentar,
      };
}