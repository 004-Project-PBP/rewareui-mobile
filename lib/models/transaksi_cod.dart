import 'dart:convert';

List<TransaksiCod> transaksiCodFromJson(String str) =>
    List<TransaksiCod>.from(json.decode(str).map((x) => TransaksiCod.fromJson(x)));

String transaksiCodToJson(List<TransaksiCod> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class TransaksiCod {
  final String id;
  final int listing;
  final int buyer;
  final int seller;
  final String titikCod;
  final DateTime jadwalTemu;
  final String catatanBuyer;
  final String status;
  final String alasanBatal;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;

  TransaksiCod({
    required this.id,
    required this.listing,
    required this.buyer,
    required this.seller,
    required this.titikCod,
    required this.jadwalTemu,
    required this.catatanBuyer,
    required this.status,
    required this.alasanBatal,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
  });

  factory TransaksiCod.fromJson(Map<String, dynamic> json) => TransaksiCod(
        id: json["id"],
        listing: json["listing"],
        buyer: json["buyer"],
        seller: json["seller"],
        titikCod: json["titik_cod"],
        jadwalTemu: DateTime.parse(json["jadwal_temu"]),
        catatanBuyer: json["catatan_buyer"] ?? "",
        status: json["status"],
        alasanBatal: json["alasan_batal"] ?? "",
        createdAt: DateTime.parse(json["created_at"]),
        updatedAt: DateTime.parse(json["updated_at"]),
        completedAt: json["completed_at"] == null
            ? null
            : DateTime.parse(json["completed_at"]),
      );

  Map<String, dynamic> toJson() => {
        "listing": listing,
        "buyer": buyer,
        "seller": seller,
        "titik_cod": titikCod,
        "jadwal_temu": jadwalTemu.toIso8601String(),
        "catatan_buyer": catatanBuyer,
        "status": status,
        "alasan_batal": alasanBatal,
        "completed_at": completedAt?.toIso8601String(),
      };
}