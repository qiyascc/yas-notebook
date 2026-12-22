// Qiyas CC

import 'package:flutter/cupertino.dart';

import 'backup.dart';
import 'format.dart';
import 'models.dart';
import 'pdf_page.dart';
import 'sheets.dart';
import 'store.dart';
import 'ui.dart';

class DetailPage extends StatefulWidget {
  final String id;
  const DetailPage({super.key, required this.id});
  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  final _search = TextEditingController();
  String _q = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _openPdf(Mourn m) =>
      Navigator.of(context).push(CupertinoPageRoute(builder: (_) => PdfPage(mournId: m.id)));

  void _toggleInfo() {
    store.infoOpen = !store.infoOpen;
    store.changed();
  }

  Future<void> _menu(Mourn m) async {
    final act = await showCupertinoModalPopup<String>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(m.name),
        actions: [
          CupertinoActionSheetAction(onPressed: () => Navigator.pop(ctx, 'edit'), child: const Text('Adı / tarixi dəyiş')),
          CupertinoActionSheetAction(onPressed: () => Navigator.pop(ctx, 'pdf'), child: const Text('PDF çıxar')),
          CupertinoActionSheetAction(onPressed: () => Navigator.pop(ctx, 'export'), child: const Text('Yalnız bu yası ixrac et')),
          CupertinoActionSheetAction(
              isDestructiveAction: true, onPressed: () => Navigator.pop(ctx, 'del'), child: const Text('Yası sil')),
        ],
        cancelButton: CupertinoActionSheetAction(onPressed: () => Navigator.pop(ctx), child: const Text('Ləğv et')),
      ),
    );
    if (!mounted || act == null) return;
    switch (act) {
      case 'edit':
        await showMournSheet(context, edit: m);
      case 'pdf':
        _openPdf(m);
      case 'export':
        await exportFlow(context, [m]);
      case 'del':
        if (await confirm(context, 'Yas silinsin?', '“${m.name}” və ${m.guests.length} qeyd birdəfəlik silinəcək.')) {
          store.mourns.removeWhere((x) => x.id == m.id);
          store.changed();
          if (mounted) {
            Navigator.pop(context);
            toast(context, 'Silindi');
          }
        }
    }
  }

  Future<void> _pickSort(BuildContext context) async {
    final k = await showCupertinoModalPopup<String>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: const Text('Siyahını necə düzək?'),
        actions: [
          for (final s in sorts)
            CupertinoActionSheetAction(
              isDefaultAction: s.key == store.sort,
              onPressed: () => Navigator.pop(ctx, s.key),
              child: Text(s.key == store.sort ? '✓  ${s.label}' : s.label),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(onPressed: () => Navigator.pop(ctx), child: const Text('Ləğv et')),
      ),
    );
    if (k != null) {
      store.sort = k;
      store.changed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final m = store.find(widget.id);
        if (m == null) return const CupertinoPageScaffold(child: SizedBox());
        final d = m.death;
        final q = azLower(_q.trim());
        final items = q.isEmpty
            ? m.guests
            : m.guests.where((g) => azLower(g.name).contains(q) || azLower(g.place).contains(q)).toList();
        final sorted = sortGuests(items, store.sort);

        return CupertinoPageScaffold(
          child: Stack(children: [
            CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                CupertinoSliverNavigationBar(
                  largeTitle: Row(children: [
                    Expanded(child: Text(m.name, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    _InfoToggle(open: store.infoOpen, onTap: _toggleInfo),
                    const SizedBox(width: 16),
                  ]),
                  middle: Text(m.name),
                  alwaysShowMiddle: false,
                  previousPageTitle: 'Yaslar',
                  border: null,
                  trailing: CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: () => _menu(m),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(CupertinoIcons.ellipsis_circle, color: C.text.of(context), size: 22),
                      const SizedBox(width: 4),
                      Text('Menyu', style: TextStyle(fontSize: 16, color: C.text.of(context))),
                    ]),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.paddingOf(context).bottom + 110),
                  sliver: SliverList.list(children: [
                    AnimatedSize(
                      duration: const Duration(milliseconds: 280),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.topCenter,
                      child: store.infoOpen
                          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                              Text('Vəfat: ${fmtDate(d)}, ${weekdays[d.weekday]}',
                                  style: TextStyle(fontSize: 15, color: C.text2.of(context))),
                              const SizedBox(height: 12),
                              _Hero(m),
                              const SectionHeader('Xüsusi günlər'),
                              DayChips(death: d, onCard: false),
                              if (m.guests.isNotEmpty) const SectionHeader('Gələnlər'),
                            ])
                          : const SizedBox(width: double.infinity, height: 6),
                    ),
                    if (m.guests.isNotEmpty) ...[
                      Row(children: [
                        Expanded(
                          child: CupertinoSearchTextField(
                            controller: _search,
                            placeholder: 'Ad və ya kənd axtar',
                            onChanged: (v) => setState(() => _q = v),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _ToolButton(icon: CupertinoIcons.doc_text, label: 'PDF', onTap: () => _openPdf(m)),
                      ]),
                      const SizedBox(height: 8),
                      _ToolButton(
                        icon: CupertinoIcons.arrow_up_arrow_down,
                        label: 'Sıralama: ${sortLabel(store.sort)}',
                        expand: true,
                        onTap: () => _pickSort(context),
                      ),
                    ],
                    ..._list(context, m, sorted, q.isNotEmpty),
                  ]),
                ),
              ],
            ),
            if (!keyboard) Fab(label: 'Gələn əlavə et', onTap: () => showGuestSheet(context, m)),
          ]),
        );
      },
    );
  }

  List<Widget> _list(BuildContext context, Mourn m, List<Guest> sorted, bool searching) {
    if (m.guests.isEmpty) {
      return [
        const SizedBox(height: 50),
        Center(
          child: Pressable(
            scale: 0.93,
            onTap: () => showGuestSheet(context, m),
            child: Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(color: C.text.of(context), shape: BoxShape.circle),
              child: Icon(CupertinoIcons.add, size: 40, color: C.inverse.of(context)),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text('Hələ heç kim yazılmayıb',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: C.text.of(context))),
        const SizedBox(height: 4),
        Text('Aşağıdakı «Gələn əlavə et» düyməsinə basıb yasa gələnləri və yazdırdıqları pulu qeyd edin.',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: C.text2.of(context))),
      ];
    }
    if (sorted.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.all(30),
          child: Text('“$_q” üzrə nəticə yoxdur',
              textAlign: TextAlign.center, style: TextStyle(color: C.text2.of(context))),
        ),
      ];
    }
    void open(Guest g) => showGuestSheet(context, m, edit: g);
    final hint = Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Text('Düzəltmək və ya silmək üçün adın üstünə basın.',
          textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: C.text3.of(context))),
    );
    if (store.sort == 'place') {
      return [
        for (final gr in groupByPlace(sorted)) ...[
          SectionHeader(gr.place, strong: true, right: '${gr.items.length} nəfər · ${money(gr.sum)}'),
          ...groupRows(indent: 64, [for (final g in gr.items) GuestTile(g, showPlace: false, onTap: () => open(g))]),
        ],
        hint,
      ];
    }
    final sum = sorted.fold<double>(0, (s, g) => s + g.amount);
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 7),
        child: Text('${searching ? 'Tapıldı: ' : ''}${sorted.length} nəfər · ${money(sum)}',
            style: TextStyle(fontSize: 13, color: C.text2.of(context), fontFeatures: tabular)),
      ),
      ...groupRows(indent: 64, [for (final g in sorted) GuestTile(g, onTap: () => open(g))]),
      hint,
    ];
  }
}

class _InfoToggle extends StatelessWidget {
  final bool open;
  final VoidCallback onTap;
  const _InfoToggle({required this.open, required this.onTap});
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: open ? 'Məlumatı bağla' : 'Məlumatı aç',
        child: Pressable(
          onTap: onTap,
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: C.fill.of(context), shape: BoxShape.circle),
            child: AnimatedRotation(
              turns: open ? 0 : 0.5,
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              child: Icon(CupertinoIcons.chevron_up, size: 19, color: C.text.of(context)),
            ),
          ),
        ),
      );
}

class _Hero extends StatelessWidget {
  final Mourn m;
  const _Hero(this.m);
  @override
  Widget build(BuildContext context) {
    final fg = C.inverse.of(context);
    final n = m.guests.length;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: C.text.of(context), borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('ÜMUMİ YAZILAN',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.8, color: fg.withValues(alpha: 0.65))),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: m.total),
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => Text(money(v),
                style: TextStyle(
                    fontSize: 42, fontWeight: FontWeight.w800, color: fg, letterSpacing: -1, fontFeatures: tabular)),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '$n nəfər${n > 0 ? '   ·   Orta: ${money(m.total / n)}' : ''}',
          style: TextStyle(fontSize: 14, color: fg.withValues(alpha: 0.8)),
        ),
      ]),
    );
  }
}

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool expand;
  const _ToolButton({required this.icon, required this.label, required this.onTap, this.expand = false});
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: C.fill.of(context), borderRadius: BorderRadius.circular(10)),
          child: Row(mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min, children: [
            Icon(icon, size: 18, color: C.text.of(context)),
            const SizedBox(width: 7),
            if (expand)
              Expanded(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: C.text.of(context))),
              )
            else
              Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: C.text.of(context))),
            if (expand) Icon(CupertinoIcons.chevron_down, size: 15, color: C.text2.of(context)),
          ]),
        ),
      );
}
