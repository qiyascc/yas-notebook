// Qiyas CC

import 'package:flutter/cupertino.dart';

import 'detail.dart';
import 'format.dart';
import 'models.dart';
import 'search.dart';
import 'settings.dart';
import 'sheets.dart';
import 'store.dart';
import 'ui.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _open(BuildContext context, String id) =>
      Navigator.of(context).push(CupertinoPageRoute(builder: (_) => DetailPage(id: id)));

  Future<void> _add(BuildContext context) async {
    final id = await showMournSheet(context);
    if (id != null && context.mounted) _open(context, id);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final list = List<Mourn>.from(store.mourns)
          ..sort((a, b) {
            final c = b.deathDate.compareTo(a.deathDate);
            return c != 0 ? c : b.createdAt.compareTo(a.createdAt);
          });
        final grand = list.fold<double>(0, (s, m) => s + m.total);
        final people = list.fold<int>(0, (s, m) => s + m.guests.length);

        return CupertinoPageScaffold(
          child: Stack(children: [
            CustomScrollView(slivers: [
              CupertinoSliverNavigationBar(
                largeTitle: Row(children: [
                  const Expanded(child: Text('Yaslar')),
                  if (list.isNotEmpty)
                    CircleButton(
                      icon: CupertinoIcons.search,
                      label: 'Bütün yaslarda axtar',
                      onTap: () =>
                          Navigator.of(context).push(CupertinoPageRoute(builder: (_) => const SearchPage())),
                    ),
                  const SizedBox(width: 16),
                ]),
                middle: const Text('Yaslar'),
                alwaysShowMiddle: false,
                border: null,
                trailing: CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () =>
                      Navigator.of(context).push(CupertinoPageRoute(builder: (_) => const SettingsPage())),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(CupertinoIcons.gear_alt, color: C.text.of(context), size: 22),
                    const SizedBox(width: 4),
                    Text('Ayarlar', style: TextStyle(fontSize: 16, color: C.text.of(context))),
                  ]),
                ),
              ),
              if (list.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _Empty(onAdd: () => _add(context)),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, MediaQuery.paddingOf(context).bottom + 110),
                  sliver: SliverList.list(children: [
                    Row(children: [
                      Expanded(flex: 3, child: _Stat('Bütün yaslarda yazılan', money(grand))),
                      const SizedBox(width: 10),
                      Expanded(flex: 2, child: _Stat('Gələnlər', '$people nəfər')),
                    ]),
                    SectionHeader('Yaslar (${list.length})', right: 'Açmaq üçün basın'),
                    for (final m in list) _MournCard(m, onTap: () => _open(context, m.id)),
                  ]),
                ),
            ]),
            if (list.isNotEmpty) Fab(label: 'Yas əlavə et', onTap: () => _add(context)),
          ]),
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  final String k, v;
  const _Stat(this.k, this.v);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: C.card.of(context), borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(k, style: TextStyle(fontSize: 13, color: C.text2.of(context))),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(v,
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w700, color: C.text.of(context), fontFeatures: tabular)),
          ),
        ]),
      );
}

class _MournCard extends StatelessWidget {
  final Mourn m;
  final VoidCallback onTap;
  const _MournCard(this.m, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    final d = m.death;
    return Pressable(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: C.card.of(context),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 16, offset: Offset(0, 4))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(m.name,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: C.text.of(context), height: 1.2)),
                const SizedBox(height: 3),
                Text('Vəfat: ${fmtDate(d)}, ${weekdays[d.weekday]}',
                    style: TextStyle(fontSize: 14, color: C.text2.of(context))),
              ]),
            ),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('Yazılan', style: TextStyle(fontSize: 12, color: C.text2.of(context))),
              Text(money(m.total),
                  style: TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w800, color: C.text.of(context), fontFeatures: tabular)),
              const SizedBox(height: 2),
              Text('${m.guests.length} nəfər', style: TextStyle(fontSize: 13, color: C.text2.of(context))),
            ]),
          ]),
          const SizedBox(height: 14),
          DayChips(death: d),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            Text('Aç', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: C.text2.of(context))),
            Icon(CupertinoIcons.chevron_right, size: 15, color: C.text2.of(context)),
          ]),
        ]),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final VoidCallback onAdd;
  const _Empty({required this.onAdd});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(32, 0, 32, 80),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Pressable(
            onTap: onAdd,
            scale: 0.93,
            child: Container(
              width: 104,
              height: 104,
              decoration: BoxDecoration(
                color: C.text.of(context),
                shape: BoxShape.circle,
                boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 8))],
              ),
              child: Icon(CupertinoIcons.add, size: 50, color: C.inverse.of(context)),
            ),
          ),
          const SizedBox(height: 12),
          Text('Yas əlavə et', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: C.text.of(context))),
          const SizedBox(height: 28),
          Text('Hələ yas yoxdur',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: C.text.of(context))),
          const SizedBox(height: 6),
          Text('Kimsə vəfat edibsə, yuxarıdakı düyməyə basıb yası yaradın. Sonra yasa gələnləri və yazdırdıqları pulu qeyd edəcəksiniz.',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: C.text2.of(context))),
        ]),
      );
}
