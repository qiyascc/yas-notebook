// Qiyas CC

import 'package:flutter_test/flutter_test.dart';
import 'package:yas_defteri/format.dart';
import 'package:yas_defteri/models.dart';

List<String> days(int y, int m, int d) => memorialDays(DateTime(y, m, d)).map((x) => ymd(x.date)).toList();

void main() {
  test('İstifadəçinin nümunəsi: 14 Dekabr 2026', () {
    expect(days(2026, 12, 14), ['2026-12-16', '2026-12-20', '2027-01-22']);
  });
  test('Ay sonu, fevral, uzun il, il keçidi', () {
    expect(days(2027, 1, 31), ['2027-02-02', '2027-02-06', '2027-03-11']);
    expect(days(2028, 1, 31), ['2028-02-02', '2028-02-06', '2028-03-10']);
    expect(days(2028, 2, 28), ['2028-03-01', '2028-03-05', '2028-04-07']);
    expect(days(2028, 2, 29), ['2028-03-02', '2028-03-06', '2028-04-08']);
    expect(days(2027, 2, 27), ['2027-03-01', '2027-03-05', '2027-04-07']);
    expect(days(2026, 12, 30), ['2027-01-01', '2027-01-05', '2027-02-07']);
    expect(days(2026, 4, 29), ['2026-05-01', '2026-05-05', '2026-06-07']);
    expect(days(2100, 2, 27), ['2100-03-01', '2100-03-05', '2100-04-07']);
  });
  test('Bütün günlər üçün fərq dəqiq 2/6/39 gündür (10 il)', () {
    var d = DateTime(2025, 1, 1);
    while (d.year < 2035) {
      final m = memorialDays(d);
      expect([for (final x in m) daysBetween(d, x.date)], [2, 6, 39], reason: ymd(d));
      d = DateTime(d.year, d.month, d.day + 1);
    }
  });
  test('Azərbaycan əlifbası ilə sıralama', () {
    final l = ['Zakir', 'Əli', 'Çingiz', 'Elçin', 'İlqar', 'Ilham', 'Ömər', 'Oqtay', 'Şahin', 'Səbinə', 'Qəzənfər', 'Kamal', 'Xəyal', 'Həsən'];
    l.sort(azCompare);
    expect(l, ['Çingiz', 'Elçin', 'Əli', 'Həsən', 'Xəyal', 'Ilham', 'İlqar', 'Kamal', 'Qəzənfər', 'Oqtay', 'Ömər', 'Səbinə', 'Şahin', 'Zakir']);
  });
  test('Axtarış ş/s, ç/c, ə/e, ü/u, ö/o, ğ/g, ı/i fərqinə baxmır', () {
    bool hit(String name, String q) =>
        matchesWords(Guest(id: '1', name: name, place: 'Şəki', amount: 1, time: 1), searchWords(q));
    for (final q in ['Elçin', 'elcin', 'ELCIN', 'ELÇİN', 'elç', 'seki elcin', 'məmmədov elcin', 'Memmedov']) {
      expect(hit('Elçin Məmmədov', q), true, reason: q);
      expect(hit('Elcin Memmedov', q), true, reason: q);
    }
    expect(hit('Gülşən Öztürk', 'gulsen ozturk'), true);
    expect(hit('Ağasıf Çıraqov', 'agasif ciraqov'), true);
    expect(hit('İlqar Işıqov', 'ilqar isiqov'), true);
    expect(hit('Hélène Lefèvre', 'helene lefevre'), true);
    expect(hit('Elçin Məmmədov', 'elxan'), false);
  });
  test('Pul formatı', () {
    expect(money(1250), '1 250 ₼');
    expect(money(50.5), '50,50 ₼');
    expect(parseAmount('12,5'), 12.5);
    expect(parseAmount('abc'), null);
  });
}
