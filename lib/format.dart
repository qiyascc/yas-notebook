// Qiyas CC

import 'models.dart';

const months = [
  'Yanvar', 'Fevral', 'Mart', 'Aprel', 'May', 'İyun',
  'İyul', 'Avqust', 'Sentyabr', 'Oktyabr', 'Noyabr', 'Dekabr'
];
const monthsShort = ['Yan', 'Fev', 'Mar', 'Apr', 'May', 'İyn', 'İyl', 'Avq', 'Sen', 'Okt', 'Noy', 'Dek'];

const weekdays = [
  '', 'Bazar ertəsi', 'Çərşənbə axşamı', 'Çərşənbə', 'Cümə axşamı', 'Cümə', 'Şənbə', 'Bazar'
];

String two(int n) => n.toString().padLeft(2, '0');
String fmtDate(DateTime d) => '${d.day} ${months[d.month - 1]} ${d.year}';
String fmtDateShort(DateTime d) => '${d.day} ${monthsShort[d.month - 1]}';
String fmtDateTime(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return '${d.day} ${monthsShort[d.month - 1]} ${d.year}, ${two(d.hour)}:${two(d.minute)}';
}

DateTime dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime today() => dayOnly(DateTime.now());

String money(num v) {
  final n = (v * 100).round();
  final neg = n < 0;
  final abs = n.abs();
  final intPart = (abs ~/ 100).toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ' ');
  final frac = abs % 100;
  return '${neg ? '−' : ''}$intPart${frac != 0 ? ',${two(frac)}' : ''} ₼';
}

double? parseAmount(String s) {
  final t = s.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.');
  if (t.isEmpty) return null;
  final v = double.tryParse(t);
  if (v == null || v.isNaN || v.isInfinite || v < 0) return null;
  return (v * 100).roundToDouble() / 100;
}

const _alphabet = 'abcçdeəfgğhxıijkqlmnoöprsştuüvyz';
final Map<int, int> _order = {
  for (var i = 0; i < _alphabet.length; i++) _alphabet.codeUnitAt(i): i,
};

String azLower(String s) => s.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();

const _plain = {
  'ə': 'e', 'ı': 'i', 'ş': 's', 'ç': 'c', 'ğ': 'g', 'ö': 'o', 'ü': 'u',
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', 'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a',
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', 'ó': 'o', 'ò': 'o', 'ô': 'o', 'ú': 'u', 'ù': 'u', 'û': 'u', 'ñ': 'n',
};
final _plainRe = RegExp('[${_plain.keys.join()}]');

String searchKey(String s) => azLower(s).replaceAllMapped(_plainRe, (m) => _plain[m[0]]!);

List<String> searchWords(String q) => searchKey(q).split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

bool matchesWords(Guest g, List<String> words) {
  final text = searchKey('${g.name} ${g.place}');
  return words.every(text.contains);
}

int azCompare(String a, String b) {
  final x = azLower(a.trim()), y = azLower(b.trim());
  final n = x.length < y.length ? x.length : y.length;
  for (var i = 0; i < n; i++) {
    final ca = x.codeUnitAt(i), cb = y.codeUnitAt(i);
    if (ca == cb) continue;
    final oa = _order[ca] ?? (100 + ca), ob = _order[cb] ?? (100 + cb);
    if (oa != ob) return oa.compareTo(ob);
  }
  return x.length.compareTo(y.length);
}

String initials(String name) {
  final p = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
  if (p.isEmpty) return '?';
  String up(String s) => s.replaceAll('i', 'İ').toUpperCase();
  return up(p.first[0]) + (p.length > 1 ? up(p.last[0]) : '');
}

class MemorialDay {
  final String label;
  final DateTime date;
  const MemorialDay(this.label, this.date);
}

List<MemorialDay> memorialDays(DateTime death) {
  final d = dayOnly(death);
  DateTime add(int n) => DateTime(d.year, d.month, d.day + n);
  return [
    MemorialDay('Üçü', add(2)),
    MemorialDay('Yeddisi', add(6)),
    MemorialDay('Qırxı', add(39)),
  ];
}

int daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

class SortOpt {
  final String key, label, short;
  const SortOpt(this.key, this.label, this.short);
}

const sorts = [
  SortOpt('time-desc', 'Ən yeni gələn', 'Yeni'),
  SortOpt('time-asc', 'Ən köhnə gələn', 'Köhnə'),
  SortOpt('name', 'Ad (A–Z)', 'Ad A–Z'),
  SortOpt('place', 'Yer / kənd (A–Z)', 'Kənd'),
  SortOpt('amount-desc', 'Məbləğ (çoxdan aza)', 'Məbləğ ↓'),
  SortOpt('amount-asc', 'Məbləğ (azdan çoxa)', 'Məbləğ ↑'),
];

String sortLabel(String key) =>
    sorts.firstWhere((s) => s.key == key, orElse: () => sorts.first).label;

const noPlace = 'Yer qeyd olunmayıb';

int _placeCmp(Guest a, Guest b) {
  final pa = a.place.trim(), pb = b.place.trim();
  if (pa.isEmpty != pb.isEmpty) return pa.isEmpty ? 1 : -1;
  return azCompare(pa, pb);
}

List<Guest> sortGuests(List<Guest> list, String key) {
  final a = List<Guest>.from(list);
  switch (key) {
    case 'time-asc':
      a.sort((x, y) => x.time.compareTo(y.time));
    case 'name':
      a.sort((x, y) {
        final c = azCompare(x.name, y.name);
        return c != 0 ? c : x.time.compareTo(y.time);
      });
    case 'place':
      a.sort((x, y) {
        final c = _placeCmp(x, y);
        return c != 0 ? c : azCompare(x.name, y.name);
      });
    case 'amount-desc':
      a.sort((x, y) {
        final c = y.amount.compareTo(x.amount);
        return c != 0 ? c : azCompare(x.name, y.name);
      });
    case 'amount-asc':
      a.sort((x, y) {
        final c = x.amount.compareTo(y.amount);
        return c != 0 ? c : azCompare(x.name, y.name);
      });
    default:
      a.sort((x, y) => y.time.compareTo(x.time));
  }
  return a;
}

List<Guest> stableByPlace(List<Guest> sorted) {
  final idx = {for (var i = 0; i < sorted.length; i++) sorted[i]: i};
  final a = List<Guest>.from(sorted);
  a.sort((x, y) {
    final c = _placeCmp(x, y);
    return c != 0 ? c : idx[x]!.compareTo(idx[y]!);
  });
  return a;
}

class PlaceGroup {
  final String place;
  final List<Guest> items = [];
  double sum = 0;
  PlaceGroup(this.place);
}

List<PlaceGroup> groupByPlace(List<Guest> sorted) {
  final out = <PlaceGroup>[];
  PlaceGroup? cur;
  for (final g in sorted) {
    final p = g.place.trim().isEmpty ? noPlace : g.place.trim();
    if (cur == null || azLower(cur.place) != azLower(p)) {
      cur = PlaceGroup(p);
      out.add(cur);
    }
    cur.items.add(g);
    cur.sum += g.amount;
  }
  return out;
}
