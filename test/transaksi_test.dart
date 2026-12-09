import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/models/profile.dart';
import '../lib/models/transaksi_cod.dart';
import '../lib/screens/transaction_page.dart';
import '../lib/services/auth_service.dart';

final _sampleTransaksiJson = jsonEncode([
  {
    'id': 'tx-1',
    'listing': 101,
    'buyer': 9,
    'seller': 11,
    'titik_cod': 'titik-1',
    'jadwal_temu': '2026-12-10T10:00:00.000Z',
    'catatan_buyer': 'Ketemu dekat Stasiun UI',
    'status': 'DIAJUKAN',
    'alasan_batal': '',
    'created_at': '2026-12-09T08:00:00.000Z',
    'updated_at': '2026-12-09T08:00:00.000Z',
    'completed_at': null,
  },
  {
    'id': 'tx-2',
    'listing': 102,
    'buyer': 9,
    'seller': 11,
    'titik_cod': 'titik-1',
    'jadwal_temu': '2026-12-11T14:30:00.000Z',
    'catatan_buyer': 'Sudah diterima',
    'status': 'SELESAI',
    'alasan_batal': '',
    'created_at': '2026-12-08T08:00:00.000Z',
    'updated_at': '2026-12-09T09:00:00.000Z',
    'completed_at': '2026-12-09T09:00:00.000Z',
  },
  {
    'id': 'tx-3',
    'listing': 103,
    'buyer': 99,
    'seller': 100,
    'titik_cod': 'titik-1',
    'jadwal_temu': '2026-12-12T09:00:00.000Z',
    'catatan_buyer': 'Transaksi user lain',
    'status': 'DIAJUKAN',
    'alasan_batal': '',
    'created_at': '2026-12-09T08:00:00.000Z',
    'updated_at': '2026-12-09T08:00:00.000Z',
    'completed_at': null,
  },
]);

UserProfile _makeProfile({
  required int idUser,
  required String email,
  String role = 'buyer',
  bool isAdmin = false,
}) {
  return UserProfile.fromJson({
    'id_user': idUser,
    'is_admin': isAdmin,
    'email': email,
    'name': email,
    'role': role,
    'display_name': '',
    'faculty': '',
    'batch': null,
    'phone': '',
    'photo_url': '',
    'cod_point': '',
    'is_verified': false,
    'is_complete': false,
  });
}

void main() {
  group('TransaksiCod model', () {
    test('parses JSON list and defaults nullable strings to empty', () {
      final raw = jsonEncode([
        {
          'id': 'tx-nulls',
          'listing': 5,
          'buyer': 9,
          'seller': 11,
          'titik_cod': 'titik-1',
          'jadwal_temu': '2026-12-10T10:00:00.000Z',
          'catatan_buyer': null,
          'status': 'DIAJUKAN',
          'alasan_batal': null,
          'created_at': '2026-12-09T08:00:00.000Z',
          'updated_at': '2026-12-09T08:00:00.000Z',
          'completed_at': null,
        },
      ]);

      final list = transaksiCodFromJson(raw);
      expect(list, hasLength(1));
      final tx = list.first;
      expect(tx.id, 'tx-nulls');
      expect(tx.listing, 5);
      expect(tx.buyer, 9);
      expect(tx.seller, 11);
      expect(tx.catatanBuyer, '');
      expect(tx.alasanBatal, '');
      expect(tx.completedAt, isNull);
    });

    test('serializes toJson with expected API payload fields', () {
      final jadwal = DateTime.utc(2026, 12, 10, 10, 0);
      final completed = DateTime.utc(2026, 12, 10, 12, 0);
      final tx = TransaksiCod(
        id: 'tx-1',
        listing: 101,
        buyer: 9,
        seller: 11,
        titikCod: 'titik-1',
        jadwalTemu: jadwal,
        catatanBuyer: 'Bawa jaket',
        status: 'SELESAI',
        alasanBatal: '',
        createdAt: jadwal,
        updatedAt: completed,
        completedAt: completed,
      );

      final jsonMap = tx.toJson();
      expect(jsonMap['listing'], 101);
      expect(jsonMap['buyer'], 9);
      expect(jsonMap['seller'], 11);
      expect(jsonMap['titik_cod'], 'titik-1');
      expect(jsonMap['status'], 'SELESAI');
      expect(jsonMap['jadwal_temu'], jadwal.toIso8601String());
      expect(jsonMap['completed_at'], completed.toIso8601String());
      expect(jsonMap.containsKey('id'), isFalse);
    });

    test('rounds high-precision map coordinates to max 9 total digits', () {
      final lat = double.parse((-6.359708123456789).toStringAsFixed(6));
      final lng = double.parse((106.82649498765432).toStringAsFixed(6));

      expect(lat, -6.359708);
      expect(lng, 106.826495);
      expect(lat.abs().toString().replaceAll('.', '').length, lessThanOrEqualTo(9));
      expect(lng.abs().toString().replaceAll('.', '').length, lessThanOrEqualTo(9));
    });
  });

  group('TransactionPage widget tests', () {
    setUp(() {
      HttpOverrides.global = _FakeHttpOverrides((method, uri) {
        final path = uri.path.toLowerCase();
        if (path.contains('titik') ||
            path.contains('ulasan') ||
            path.contains('listing')) {
          return (200, '[]');
        }
        if (path.contains('logout')) {
          return (200, '{}');
        }
        return (200, _sampleTransaksiJson);
      });
    });

    tearDown(() {
      HttpOverrides.global = null;
    });

    Future<void> pumpPage(WidgetTester tester, AuthService auth) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(home: TransactionPage(auth: auth)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('Logged-out user sees login prompt and no admin button',
        (tester) async {
      final auth = AuthService();
      await pumpPage(tester, auth);

      expect(find.text('Transaksi COD'), findsOneWidget);
      expect(
        find.text(
          'Silakan login di tab Profil untuk melihat dan mengajukan transaksi COD.',
        ),
        findsOneWidget,
      );
      expect(find.text('Ajukan Transaksi COD'), findsNothing);

      await tester.tap(find.text('Titik COD'));
      await tester.pumpAndSettle();
      expect(find.text('Tambah Titik COD'), findsNothing);
    });

    testWidgets('Buyer sees own transactions, Beri Ulasan on SELESAI, no Terima',
        (tester) async {
      final auth = AuthService()
        ..profile = _makeProfile(
          idUser: 9,
          email: 'john.buyer@ui.ac.id',
          role: 'buyer',
        );
      await pumpPage(tester, auth);

      expect(find.text('Ajukan Transaksi COD'), findsOneWidget);
      expect(find.text('Listing #101'), findsOneWidget);
      expect(find.text('Listing #102'), findsOneWidget);
      expect(find.text('Listing #103'), findsNothing);
      expect(find.textContaining('Pembeli'), findsNWidgets(2));
      expect(find.text('Beri Ulasan'), findsOneWidget);

      await tester.tap(find.text('Detail').first);
      await tester.pumpAndSettle();
      expect(find.text('Batalkan'), findsOneWidget);
      expect(find.text('Tutup'), findsOneWidget);
      expect(find.text('Terima'), findsNothing);
    });

    testWidgets('Seller sees Penjual label and Terima button on DIAJUKAN',
        (tester) async {
      final auth = AuthService()
        ..profile = _makeProfile(
          idUser: 11,
          email: 'john.seller2@ui.ac.id',
          role: 'seller',
        );
      await pumpPage(tester, auth);

      expect(find.text('Listing #101'), findsOneWidget);
      expect(find.text('Listing #103'), findsNothing);
      expect(find.textContaining('Penjual'), findsNWidgets(2));

      await tester.tap(find.text('Detail').first);
      await tester.pumpAndSettle();
      expect(find.text('Terima'), findsOneWidget);
      expect(find.text('Batalkan'), findsOneWidget);
    });

    testWidgets('Admin sees all transactions, Tambah Titik COD, and reacts to logout',
        (tester) async {
      final auth = AuthService()
        ..profile = _makeProfile(
          idUser: 8,
          email: 'john.admin@ui.ac.id',
          isAdmin: true,
        );
      await pumpPage(tester, auth);

      expect(find.text('Listing #101'), findsOneWidget);
      expect(find.text('Listing #102'), findsOneWidget);
      expect(find.text('Listing #103'), findsOneWidget);
      expect(find.textContaining('Admin'), findsNWidgets(3));
      expect(find.text('Beri Ulasan'), findsNothing);

      await tester.tap(find.text('Titik COD'));
      await tester.pumpAndSettle();
      expect(find.text('Tambah Titik COD'), findsOneWidget);

      await auth.logout();
      await tester.pumpAndSettle();
      expect(find.text('Tambah Titik COD'), findsNothing);

      await tester.tap(find.text('Riwayat'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Silakan login di tab Profil untuk melihat dan mengajukan transaksi COD.',
        ),
        findsOneWidget,
      );
    });
  });
}

typedef _Responder = (int statusCode, String body) Function(
  String method,
  Uri uri,
);

class _FakeHttpOverrides extends HttpOverrides {
  _FakeHttpOverrides(this._responder);
  final _Responder _responder;

  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      _FakeHttpClient(_responder);
}

class _FakeHttpClient implements HttpClient {
  _FakeHttpClient(this._responder);
  final _Responder _responder;

  @override
  bool autoUncompress = true;
  @override
  Duration? connectionTimeout;
  @override
  Duration idleTimeout = const Duration(seconds: 15);
  @override
  int? maxConnectionsPerHost;
  @override
  String? userAgent;

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async =>
      _FakeHttpClientRequest(method, url, _responder);

  @override
  Future<HttpClientRequest> getUrl(Uri url) => openUrl('GET', url);

  @override
  Future<HttpClientRequest> postUrl(Uri url) => openUrl('POST', url);

  @override
  void close({bool force = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpClientRequest implements HttpClientRequest {
  _FakeHttpClientRequest(this.method, this.uri, this._responder);

  @override
  final String method;
  @override
  final Uri uri;
  final _Responder _responder;

  @override
  final HttpHeaders headers = _FakeHttpHeaders();
  @override
  bool followRedirects = true;
  @override
  int maxRedirects = 5;
  @override
  int contentLength = -1;
  @override
  bool persistentConnection = true;
  @override
  bool bufferOutput = true;
  @override
  Encoding encoding = utf8;

  @override
  Future<void> addStream(Stream<List<int>> stream) => stream.drain<void>();

  @override
  void add(List<int> data) {}

  @override
  void write(Object? object) {}

  @override
  Future<HttpClientResponse> close() async {
    final (status, body) = _responder(method, uri);
    return _FakeHttpClientResponse(status, body);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpClientResponse extends Stream<List<int>>
    implements HttpClientResponse {
  _FakeHttpClientResponse(this.statusCode, String body)
      : _bodyBytes = utf8.encode(body) {
    headers.set('content-type', 'application/json; charset=utf-8');
  }

  final List<int> _bodyBytes;

  @override
  final int statusCode;
  @override
  final HttpHeaders headers = _FakeHttpHeaders();

  @override
  int get contentLength => _bodyBytes.length;
  @override
  String get reasonPhrase => statusCode == 200 ? 'OK' : 'Error';
  @override
  bool get isRedirect => false;
  @override
  bool get persistentConnection => false;
  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;
  @override
  List<RedirectInfo> get redirects => const [];
  @override
  List<Cookie> get cookies => const [];

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.fromIterable([_bodyBytes]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpHeaders implements HttpHeaders {
  final Map<String, List<String>> _map = {};

  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {
    _map[name.toLowerCase()] = [value.toString()];
  }

  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {
    (_map[name.toLowerCase()] ??= []).add(value.toString());
  }

  @override
  String? value(String name) => _map[name.toLowerCase()]?.firstOrNull;

  @override
  List<String>? operator [](String name) => _map[name.toLowerCase()];

  @override
  void forEach(void Function(String name, List<String> values) action) {
    _map.forEach(action);
  }

  @override
  void remove(String name, Object value) {
    _map[name.toLowerCase()]?.remove(value.toString());
  }

  @override
  void removeAll(String name) => _map.remove(name.toLowerCase());

  @override
  void clear() => _map.clear();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}