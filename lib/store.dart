// Qiyas CC

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'models.dart';

class Store extends ChangeNotifier {
  List<Mourn> mourns = [];
  int? lastExport;
  String sort = 'time-desc';
  bool infoOpen = true;

  final themeMode = ValueNotifier<String>('system');

  void setTheme(String mode) {
    themeMode.value = mode;
    changed();
  }

  late File _file;
  late File _backup;
  Future<void> _pending = Future.value();

  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    _file = File('${dir.path}/yas_defteri.json');
    _backup = File('${dir.path}/yas_defteri.bak.json');
    for (final f in [_file, _backup]) {
      try {
        if (await f.exists()) {
          _fromJson(jsonDecode(await f.readAsString()));
          return;
        }
      } catch (_) {}
    }
  }

  void _fromJson(dynamic j) {
    if (j is! Map) return;
    mourns = (j['mourns'] is List ? j['mourns'] as List : const [])
        .map(Mourn.tryParse)
        .whereType<Mourn>()
        .toList();
    final s = j['settings'];
    if (s is Map) {
      lastExport = s['lastExport'] is num ? (s['lastExport'] as num).toInt() : null;
      if (s['sort'] is String) sort = s['sort'];
      if (s['infoOpen'] is bool) infoOpen = s['infoOpen'];
      if (const ['system', 'light', 'dark'].contains(s['theme'])) themeMode.value = s['theme'];
    }
  }

  Map<String, dynamic> toJson() => {
        'app': 'yas-defteri',
        'version': 1,
        'mourns': mourns.map((m) => m.toJson()).toList(),
        'settings': {'lastExport': lastExport, 'sort': sort, 'infoOpen': infoOpen, 'theme': themeMode.value},
      };

  void changed() {
    notifyListeners();
    final text = jsonEncode(toJson());
    _pending = _pending.then((_) => _write(text)).catchError((_) {});
  }

  Future<void> _write(String text) async {
    final tmp = File('${_file.path}.tmp');
    await tmp.writeAsString(text, flush: true);
    if (await _file.exists()) await _file.copy(_backup.path);
    await tmp.rename(_file.path);
  }

  Mourn? find(String id) {
    for (final m in mourns) {
      if (m.id == id) return m;
    }
    return null;
  }

  List<String> allPlaces() {
    final seen = <String, String>{};
    for (final m in mourns) {
      for (final g in m.guests) {
        final p = g.place.trim();
        if (p.isNotEmpty) seen.putIfAbsent(p.toLowerCase(), () => p);
      }
    }
    return seen.values.toList();
  }

  static const exportExt = 'qiyascc';

  String exportJson(List<Mourn> list) => const JsonEncoder.withIndent('  ').convert({
        'app': 'yas-defteri',
        'format': exportExt,
        'version': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'mourns': list.map((m) => m.toJson()).toList(),
      });

  static List<Mourn> parseImport(String text) {
    final j = jsonDecode(text);
    final list = j is List ? j : (j is Map && j['mourns'] is List ? j['mourns'] as List : null);
    if (list == null) throw const FormatException('format');
    return list.map(Mourn.tryParse).whereType<Mourn>().toList();
  }

  void importReplace(List<Mourn> incoming) {
    mourns = incoming;
    changed();
  }

  void importMerge(List<Mourn> incoming) {
    for (final im in incoming) {
      final ex = find(im.id);
      if (ex == null) {
        mourns.add(im);
        continue;
      }
      ex.name = im.name;
      ex.deathDate = im.deathDate;
      final byId = {for (final g in ex.guests) g.id: g};
      for (final g in im.guests) {
        final old = byId[g.id];
        if (old == null) {
          ex.guests.add(g);
        } else {
          old
            ..name = g.name
            ..place = g.place
            ..amount = g.amount
            ..time = g.time;
        }
      }
    }
    changed();
  }
}

final store = Store();
