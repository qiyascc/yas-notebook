// Qiyas CC

import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yas_defteri/main.dart';
import 'package:yas_defteri/models.dart';
import 'package:yas_defteri/pdf_page.dart';
import 'package:yas_defteri/store.dart';

void main() {
  testWidgets('Yas əlavə et → gələn əlavə et → cəm görünür', (t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    await t.pumpWidget(const YasApp());
    await t.pumpAndSettle();
    expect(find.text('Hələ yas yoxdur'), findsOneWidget);

    await t.tap(find.byIcon(CupertinoIcons.add).last);
    await t.pumpAndSettle();
    expect(find.text('Yeni yas'), findsOneWidget);
    await t.enterText(find.byType(CupertinoTextField).first, 'Həsən Əliyev');
    await t.pump();
    await t.tap(find.text('Yası yarat'));
    await t.pumpAndSettle();
    expect(store.mourns.single.name, 'Həsən Əliyev');
    expect(find.text('Hələ heç kim yazılmayıb'), findsOneWidget);

    Future<void> addGuest(String n, String p, String a) async {
      Finder f(String ph) => find.ancestor(of: find.text(ph), matching: find.byType(CupertinoTextField));
      await t.enterText(f('Məs. Əli Məmmədov'), n);
      await t.enterText(f('Məs. Quba (boş qala bilər)'), p);
      await t.enterText(f('0'), a);
      await t.pump();
      await t.tap(find.text('Əlavə et'));
      await t.pumpAndSettle();
    }

    await t.tap(find.byIcon(CupertinoIcons.add).last);
    await t.pumpAndSettle();
    await addGuest('Əli Məmmədov', 'Quba', '50');
    await addGuest('Vüqar Rəhimov', 'Quba', '20,5');
    await addGuest('Ceyhun Qasımov', 'Xaçmaz', '100');
    expect(store.mourns.single.guests.length, 3);
    expect(store.mourns.single.total, 170.5);
    await t.tap(find.text('Bitir'));
    await t.pumpAndSettle();
    expect(find.text('170,50 ₼'), findsWidgets);
    expect(find.text('Əli Məmmədov'), findsOneWidget);

    await t.tap(find.textContaining('Sıralama:'));
    await t.pumpAndSettle();
    await t.tap(find.text('Yer / kənd (A–Z)'));
    await t.pumpAndSettle();
    expect(find.text('Quba'), findsOneWidget);
    expect(find.text('2 nəfər · 70,50 ₼'), findsOneWidget);
    expect(find.text('Sıralama: Yer / kənd (A–Z)'), findsOneWidget);

    store.setTheme('dark');
    await t.pumpAndSettle();
    final ctx = t.element(find.text('Əli Məmmədov'));
    expect(CupertinoTheme.brightnessOf(ctx), Brightness.dark);
    store.setTheme('light');
    await t.pumpAndSettle();
    expect(CupertinoTheme.brightnessOf(t.element(find.text('Əli Məmmədov'))), Brightness.light);
  });

  testWidgets('Məlumat paneli bağlanır, klavye açılanda düymə gizlənir', (t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    store.infoOpen = true;
    store.mourns = [
      Mourn(id: 'p', name: 'Panel', deathDate: '2026-12-14', createdAt: 1, guests: [
        Guest(id: 'g', name: 'Əli', place: 'Quba', amount: 50, time: 5),
      ]),
    ];
    await t.pumpWidget(const YasApp());
    await t.pumpAndSettle();
    await t.tap(find.text('Panel'));
    await t.pumpAndSettle();
    final search = find.byType(CupertinoSearchTextField);
    final before = t.getTopLeft(search).dy;
    expect(find.text('ÜMUMİ YAZILAN'), findsOneWidget);

    await t.tap(find.byIcon(CupertinoIcons.chevron_up));
    await t.pumpAndSettle();
    expect(find.text('ÜMUMİ YAZILAN'), findsNothing);
    expect(t.getTopLeft(search).dy, lessThan(before - 200));
    expect(store.toJson()['settings']['infoOpen'], false);

    expect(find.text('Gələn əlavə et'), findsOneWidget);
    t.view.viewInsets = const FakeViewPadding(bottom: 900);
    await t.pumpAndSettle();
    expect(find.text('Gələn əlavə et'), findsNothing);
    t.view.viewInsets = FakeViewPadding.zero;
    await t.pumpAndSettle();
    expect(find.text('Gələn əlavə et'), findsOneWidget);

    await t.tap(find.byIcon(CupertinoIcons.chevron_up));
    await t.pumpAndSettle();
    expect(find.text('ÜMUMİ YAZILAN'), findsOneWidget);
  });

  testWidgets('Ümumi axtarış adamın gəldiyi bütün yasları göstərir', (t) async {
    t.view.physicalSize = const Size(1170, 2532);
    t.view.devicePixelRatio = 3;
    store.infoOpen = true;
    store.sort = 'time-desc';
    Guest g(String id, String name) => Guest(id: id, name: name, place: 'Quba', amount: 10, time: 5);
    store.mourns = [
      Mourn(id: 'a', name: 'Birinci', deathDate: '2026-12-14', createdAt: 1, guests: [g('1', 'Sadıqov Vüqar'), g('2', 'Əli Kərimov')]),
      Mourn(id: 'b', name: 'İkinci', deathDate: '2026-11-02', createdAt: 2, guests: [g('3', 'Vüqar Sadıqov')]),
    ];
    await t.pumpWidget(const YasApp());
    await t.pumpAndSettle();
    await t.tap(find.byIcon(CupertinoIcons.search));
    await t.pumpAndSettle();
    await t.enterText(find.byType(CupertinoSearchTextField), 'vuqar sadiqov');
    await t.pumpAndSettle();
    expect(find.text('Yas: Birinci'), findsOneWidget);
    expect(find.text('Yas: İkinci'), findsOneWidget);
    expect(find.text('Əli Kərimov'), findsNothing);
    expect(find.textContaining('2 qeyd · 2 yas'), findsOneWidget);

    await t.tap(find.text('Yas: Birinci'));
    await t.pumpAndSettle();
    expect(find.textContaining('Tapıldı: 1 nəfər'), findsOneWidget);
    expect(find.text('Sadıqov Vüqar'), findsWidgets);

    t.state<NavigatorState>(find.byType(Navigator).first).pop();
    await t.pumpAndSettle();
    await t.enterText(find.byType(CupertinoSearchTextField), 'yoxdur');
    await t.pumpAndSettle();
    expect(find.textContaining('nəticə yoxdur'), findsOneWidget);
  });

  test('İxrac faylı .qiyascc və geri oxunur', () {
    final m = Mourn(id: 'a', name: 'Test', deathDate: '2026-12-14', createdAt: 1, guests: [
      Guest(id: 'g', name: 'Əli', place: 'Quba', amount: 50, time: 5),
    ]);
    expect(Store.exportExt, 'qiyascc');
    final back = Store.parseImport(store.exportJson([m]));
    expect(back.single.guests.single.name, 'Əli');
    expect(back.single.total, 50);
  });

  test('PDF yaradılır', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final m = Mourn(id: 'x', name: 'Həsən Əliyev', deathDate: '2026-12-14', createdAt: 0, guests: [
      for (var i = 0; i < 120; i++)
        Guest(id: '$i', name: 'Qonaq $i Şükürov', place: i % 3 == 0 ? 'Quba' : (i % 3 == 1 ? 'Ağdaş' : ''), amount: 10.0 + i, time: i * 60000),
    ]);
    for (final g in [true, false]) {
      final b = await buildMournPdf(m, sortKey: 'place', groupPlace: g, placeSummary: true);
      expect(b.length, greaterThan(1000));
    }
  });
}
