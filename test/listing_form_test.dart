import 'package:flutter_test/flutter_test.dart';
import 'package:rewareui_mobile/screens/listing_form_page.dart';

void main() {
  test('parseAmount accepts plain and dotted numbers only', () {
    expect(parseAmount('75000'), 75000);
    expect(parseAmount(' 1.250.000 '), 1250000);
    expect(parseAmount('75,000'), 75000);
    for (final bad in ['', '75.5', '7.50.000', '-5', 'abc', null]) {
      expect(parseAmount(bad), isNull, reason: '$bad');
    }
  });
}
