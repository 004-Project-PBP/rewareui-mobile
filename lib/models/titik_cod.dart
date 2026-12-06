import 'dart:convert';

List<TitikCod> titikCodFromJson(String str) =>
    List<TitikCod>.from(json.decode(str).map((x) => TitikCod.fromJson(x)));

String titikCodToJson(List<TitikCod> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class TitikCod {
  final String id;
  final String namaLokasi;
  final String deskripsiDetail;
  final double latitude;
  final double longitude;
  final bool isActive;

  TitikCod({
    required this.id,
    required this.namaLokasi,
    required this.deskripsiDetail,
    required this.latitude,
    required this.longitude,
    required this.isActive,
  });

  factory TitikCod.fromJson(Map<String, dynamic> json) => TitikCod(
        id: json["id"],
        namaLokasi: json["nama_lokasi"],
        deskripsiDetail: json["deskripsi_detail"] ?? "",
        latitude: double.parse(json["latitude"].toString()),
        longitude: double.parse(json["longitude"].toString()),
        isActive: json["is_active"] ?? true,
      );

  Map<String, dynamic> toJson() => {
        "nama_lokasi": namaLokasi,
        "deskripsi_detail": deskripsiDetail,
        "latitude": latitude,
        "longitude": longitude,
        "is_active": isActive,
      };
}