import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rewareui_mobile/main.dart';
import 'package:rewareui_mobile/services/auth_service.dart';

/// In-memory stand-in for the Django mobile API.
class FakeServer {
  bool loggedIn;
  Map<String, dynamic> profile = {
    'email': 'budi@ui.ac.id',
    'name': 'Budi',
    'role': 'buyer',
    'display_name': '',
    'faculty': '',
    'batch': null,
    'phone': '',
    'photo_url': '',
    'cod_point': '',
    'is_verified': false,
    'is_complete': false,
  };
  List<Map<String, dynamic>> brands = [];
  int nextId = 1;

  FakeServer({this.loggedIn = false});

  http.Response _json(Object body, [int status = 200]) => http.Response(
        jsonEncode(body),
        status,
        headers: {'content-type': 'application/json'},
      );

  http.Response handle(http.Request r) {
    final path = r.url.path;
    final body = r.body.isEmpty ? <String, dynamic>{} : jsonDecode(r.body) as Map<String, dynamic>;
    if (path == '/api/auth/login/') {
      if (body['password'] == 'rahasia123') {
        loggedIn = true;
        return _json(profile);
      }
      return _json({'detail': 'Email atau password salah.'}, 401);
    }
    if (path == '/api/auth/register/') {
      if (!(body['email'] as String).endsWith('@ui.ac.id')) {
        return _json({'email': ['Email wajib berakhiran @ui.ac.id.']}, 400);
      }
      profile = {...profile, 'email': body['email'], 'name': body['full_name'], 'role': body['role']};
      return _json(profile, 201);
    }
    if (!loggedIn) return _json({'detail': 'Not authenticated'}, 403);
    if (path == '/api/auth/logout/') {
      loggedIn = false;
      return _json({'detail': 'ok'});
    }
    if (path == '/api/profile/') {
      if (r.method == 'PATCH') {
        profile = {...profile, ...body, 'name': body['display_name'] ?? profile['name']};
        profile['is_complete'] = ['display_name', 'faculty', 'batch', 'phone', 'cod_point']
            .every((k) => profile[k] != null && profile[k] != '');
      }
      return _json(profile);
    }
    if (path == '/api/profile/brands/') {
      if (r.method == 'POST') {
        final b = {'id': nextId++, 'brand': body['brand']};
        brands.add(b);
        return _json(b, 201);
      }
      return _json(brands);
    }
    final del = RegExp(r'^/api/profile/brands/(\d+)/$').firstMatch(path);
    if (del != null) {
      brands.removeWhere((b) => b['id'] == int.parse(del.group(1)!));
      return http.Response('', 204);
    }
    return _json({}, 404);
  }

  AuthService service() => AuthService(client: MockClient((r) async => handle(r)));
}

Future<void> pumpApp(WidgetTester tester, AuthService auth) async {
  // Tall surface so the lazily built profile ListView has everything on screen.
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(RewareApp(auth: auth));
  await tester.pumpAndSettle();
}

void main() {
  onboardingTests();
  testWidgets('bottom navigation switches pages', (tester) async {
    await pumpApp(tester, FakeServer().service());
    expect(find.byKey(const Key('login-page')), findsOneWidget);

    await tester.tap(find.text('Transaksi'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Transaksi COD'), findsOneWidget);
  });

  testWidgets('login with wrong password shows the server error', (tester) async {
    await pumpApp(tester, FakeServer().service());
    await tester.enterText(find.byKey(const Key('login-email')), 'budi@ui.ac.id');
    await tester.enterText(find.byKey(const Key('login-password')), 'salah');
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Email atau password salah.'), findsOneWidget);
    expect(find.byKey(const Key('login-page')), findsOneWidget);
  });

  testWidgets('login validates empty fields', (tester) async {
    await pumpApp(tester, FakeServer().service());
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Password wajib diisi.'), findsOneWidget);
  });

  testWidgets('login then logout round trip', (tester) async {
    await pumpApp(tester, FakeServer().service());
    await tester.enterText(find.byKey(const Key('login-email')), 'budi@ui.ac.id');
    await tester.enterText(find.byKey(const Key('login-password')), 'rahasia123');
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Profil'), findsOneWidget);
    expect(find.text('budi@ui.ac.id'), findsOneWidget);

    await tester.tap(find.byTooltip('Logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Logout'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-page')), findsOneWidget);
  });

  testWidgets('existing session is restored on startup', (tester) async {
    final auth = FakeServer(loggedIn: true).service();
    await auth.restore();
    await pumpApp(tester, auth);
    expect(find.widgetWithText(AppBar, 'Profil'), findsOneWidget);
    expect(find.text('Lengkapi profilmu supaya mudah dihubungi saat COD.'), findsOneWidget);
  });

  testWidgets('register rejects non-UI email, then signs up and logs in', (tester) async {
    final server = FakeServer();
    await pumpApp(tester, server.service());
    await tester.tap(find.byKey(const Key('login-register')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('register-name')), 'Budi Santoso');
    await tester.enterText(find.byKey(const Key('register-email')), 'budi@gmail.com');
    await tester.enterText(find.byKey(const Key('register-password')), 'rahasia123');
    await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));
    await tester.pumpAndSettle();
    expect(find.text('Email wajib berakhiran @ui.ac.id.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('register-email')), 'budi@ui.ac.id');
    await tester.tap(find.widgetWithText(FilledButton, 'Daftar'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Profil'), findsOneWidget);
    expect(find.text('Budi Santoso'), findsOneWidget);
  });

  testWidgets('edit profile saves and shows new values', (tester) async {
    final auth = FakeServer(loggedIn: true).service();
    await auth.restore();
    await pumpApp(tester, auth);

    await tester.tap(find.text('Edit profil'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('edit-display')), 'Budi UI');
    await tester.enterText(find.byKey(const Key('edit-batch')), '2024');
    await tester.enterText(find.byKey(const Key('edit-phone')), '081234567890');
    await tester.tap(find.byKey(const Key('edit-faculty')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ilmu Komputer').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-cod')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Balairung').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Profil'), findsOneWidget);
    expect(find.text('Budi UI'), findsOneWidget);
    expect(find.text('Ilmu Komputer'), findsOneWidget);
    expect(find.text('2024'), findsOneWidget);
    expect(find.text('Profil lengkap'), findsOneWidget);
  });

  testWidgets('edit profile validates phone and batch', (tester) async {
    final auth = FakeServer(loggedIn: true).service();
    await auth.restore();
    await pumpApp(tester, auth);
    await tester.tap(find.text('Edit profil'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('edit-batch')), '1800');
    await tester.enterText(find.byKey(const Key('edit-phone')), 'abc');
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Angkatan harus 1950-2100.'), findsOneWidget);
    expect(find.text('Nomor kontak berisi 9-15 angka, boleh diawali +.'), findsOneWidget);
    expect(find.widgetWithText(AppBar, 'Edit profil'), findsOneWidget);
  });

  testWidgets('favourite brands can be added and removed', (tester) async {
    final auth = FakeServer(loggedIn: true).service();
    await auth.restore();
    await pumpApp(tester, auth);
    expect(find.text('Belum ada brand favorit.'), findsOneWidget);

    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Zara'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('brand-Zara')), findsOneWidget);

    // Already-chosen brands are no longer offered.
    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();
    expect(find.text('Zara'), findsOneWidget); // only the chip
    await tester.tapAt(const Offset(10, 10)); // dismiss sheet
    await tester.pumpAndSettle();

    await tester.tap(find.descendant(
      of: find.byKey(const Key('brand-Zara')),
      matching: find.byIcon(Icons.clear),
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('brand-Zara')), findsNothing);
    expect(find.text('Belum ada brand favorit.'), findsOneWidget);
  });
}

void onboardingTests() {
  testWidgets('onboarding walks through slides then opens the app', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(RewareApp(auth: FakeServer().service(), showOnboarding: true));
    await tester.pumpAndSettle();
    expect(find.text('preloved'), findsOneWidget);
    expect(find.byKey(const Key('onboarding-signin')), findsNothing);
    await tester.tap(find.byKey(const Key('onboarding-next')));
    await tester.pumpAndSettle();
    expect(find.text('bayar'), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboarding-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('onboarding-signin')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-page')), findsOneWidget);
  });
}
