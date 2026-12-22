// Qiyas CC

import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_defteri/detail.dart';
import 'package:yas_defteri/main.dart';
import 'package:yas_defteri/pdf_page.dart';
import 'package:yas_defteri/store.dart';
import 'package:yas_defteri/ui.dart';

void main() {
  final m = Store.parseImport(File('example.qiyascc').readAsStringSync());

  test('example.qiyascc idxal olunur', () {
    expect(m.single.name, 'Qiyas Sadıqov CC');
    expect(m.single.deathDate, '2026-06-28');
    expect(m.single.guests.length, 5000);
    expect(m.single.total, 74927);
  });

  testWidgets('5000 nəfərlik siyahıda yalnız görünən sətirlər qurulur', (t) async {
    store.mourns = m;
    await t.pumpWidget(const YasApp());
    await t.pumpAndSettle();
    await t.tap(find.text('Qiyas Sadıqov CC'));
    await t.pumpAndSettle();
    expect(find.byType(DetailPage), findsOneWidget);
    await t.drag(find.byType(CustomScrollView).last, const Offset(0, -600));
    await t.pumpAndSettle();
    expect(find.byType(GuestTile).evaluate().length, inInclusiveRange(1, 60));
  });

  test('5000 nəfərlik PDF yaradılır', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final b = await buildMournPdf(m.single, sortKey: 'amount-desc', groupPlace: false, placeSummary: true);
    expect(b.length, greaterThan(100000));
    final out = Platform.environment['PDF_OUT'];
    if (out != null) File(out).writeAsBytesSync(b);
  });
}
