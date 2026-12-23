import 'package:flutter_test/flutter_test.dart';
import 'package:rembo/core/format.dart';

void main() {
  test('longDate speaks the language of the results', () {
    final d = DateTime(2026, 12, 23); // a Wednesday
    expect(longDate(d), 'Wed 23 Dec 2026');
    expect(longDate(d, language: 'fr'), 'mer. 23 déc. 2026');
    expect(longDate(d, language: 'ar'), 'الأربعاء 23 ديسمبر 2026');
    expect(longDate(d, language: 'xx'), 'Wed 23 Dec 2026');
  });
}
