// Qiyas CC

import 'dart:math';

final _rnd = Random();
String newId() =>
    DateTime.now().microsecondsSinceEpoch.toRadixString(36) +
    _rnd.nextInt(1 << 30).toRadixString(36);

double _round2(num v) => (v * 100).roundToDouble() / 100;

class Guest {
  String id;
  String name;
  String place;
  double amount;

  int time;

  Guest({
    required this.id,
    required this.name,
    required this.place,
    required this.amount,
    required this.time,
  });

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'place': place, 'amount': amount, 'time': time};

  static Guest? tryParse(dynamic j) {
    if (j is! Map || j['name'] is! String) return null;
    final a = j['amount'];
    final t = j['time'];
    return Guest(
      id: (j['id'] ?? newId()).toString(),
      name: (j['name'] as String).trim(),
      place: (j['place'] ?? '').toString().trim(),
      amount: _round2(a is num ? a : (double.tryParse('$a') ?? 0)),
      time: t is num ? t.toInt() : (int.tryParse('$t') ?? DateTime.now().millisecondsSinceEpoch),
    );
  }
}

class Mourn {
  String id;
  String name;

  String deathDate;
  int createdAt;
  List<Guest> guests;

  Mourn({
    required this.id,
    required this.name,
    required this.deathDate,
    required this.createdAt,
    List<Guest>? guests,
  }) : guests = guests ?? [];

  double get total => guests.fold(0.0, (s, g) => s + g.amount);

  DateTime get death {
    final p = deathDate.split('-').map(int.tryParse).toList();
    if (p.length != 3 || p.contains(null)) return DateTime.now();
    return DateTime(p[0]!, p[1]!, p[2]!);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'deathDate': deathDate,
        'createdAt': createdAt,
        'guests': guests.map((g) => g.toJson()).toList(),
      };

  static Mourn? tryParse(dynamic j) {
    if (j is! Map || j['name'] is! String) return null;
    final dd = (j['deathDate'] ?? '').toString();
    final c = j['createdAt'];
    return Mourn(
      id: (j['id'] ?? newId()).toString(),
      name: (j['name'] as String).trim(),
      deathDate: RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(dd) ? dd : ymd(DateTime.now()),
      createdAt: c is num ? c.toInt() : DateTime.now().millisecondsSinceEpoch,
      guests: (j['guests'] is List ? j['guests'] as List : const [])
          .map(Guest.tryParse)
          .whereType<Guest>()
          .toList(),
    );
  }
}

String ymd(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
