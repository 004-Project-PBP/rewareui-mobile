import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rewareui_mobile/main.dart';

void main() {
  testWidgets('bottom navigation switches pages', (tester) async {
    await tester.pumpWidget(const RewareApp());
    expect(find.widgetWithText(AppBar, 'Profil'), findsOneWidget);

    await tester.tap(find.text('Transaksi'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Transaksi COD'), findsOneWidget);
  });
}
