// Qiyas CC

import 'package:flutter/cupertino.dart';

import 'detail.dart';
import 'format.dart';
import 'models.dart';
import 'store.dart';
import 'ui.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _search = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<(Mourn, Guest)> _find(List<String> words) => [
        for (final m in store.mourns)
          for (final g in m.guests)
            if (matchesWords(g, words)) (m, g),
      ]..sort((a, b) {
          final c = azCompare(a.$2.name, b.$2.name);
          return c != 0 ? c : b.$1.deathDate.compareTo(a.$1.deathDate);
        });

  void _open(Mourn m, Guest g) => Navigator.of(context)
      .push(CupertinoPageRoute(builder: (_) => DetailPage(id: m.id, query: g.name)));

  @override
  Widget build(BuildContext context) => CupertinoPageScaffold(
        navigationBar: const CupertinoNavigationBar(
          middle: Text('Axtarış'),
          previousPageTitle: 'Yaslar',
          border: null,
        ),
        child: SafeArea(
          bottom: false,
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: CupertinoSearchTextField(
                controller: _search,
                autofocus: true,
                placeholder: 'Ad, soyad və ya kənd',
                onChanged: (v) => setState(() => _q = v),
              ),
            ),
            Expanded(child: ListenableBuilder(listenable: store, builder: (context, _) => _results(context))),
          ]),
        ),
      );

  Widget _results(BuildContext context) {
    final words = searchWords(_q);
    if (words.isEmpty) return _message(context, 'Adı yazın, həmin adamın hansı yaslara gəldiyi görünəcək.');
    final found = _find(words);
    if (found.isEmpty) return _message(context, '“${_q.trim()}” üzrə nəticə yoxdur');
    final yas = {for (final r in found) r.$1.id}.length;
    final sum = found.fold<double>(0, (s, r) => s + r.$2.amount);
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.paddingOf(context).bottom + 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 7),
          child: Text('${found.length} qeyd · $yas yas · ${money(sum)}',
              style: TextStyle(fontSize: 13, color: C.text2.of(context), fontFeatures: tabular)),
        ),
        ...groupRows(indent: 64, [for (final (m, g) in found) GuestTile(g, mourn: m.name, onTap: () => _open(m, g))]),
      ],
    );
  }

  Widget _message(BuildContext context, String text) => Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 40, 32, 0),
          child: Text(text,
              textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: C.text2.of(context))),
        ),
      );
}
