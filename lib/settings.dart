// Qiyas CC

import 'package:flutter/cupertino.dart';

import 'backup.dart';
import 'format.dart';
import 'store.dart';
import 'ui.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final guests = store.mourns.fold<int>(0, (s, m) => s + m.guests.length);
        Widget row(IconData icon, String title, String sub, VoidCallback onTap) => CupertinoListTile(
              onTap: onTap,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              backgroundColor: C.card.of(context),
              backgroundColorActivated: C.fill.of(context),
              leading: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(color: C.text.of(context), borderRadius: BorderRadius.circular(7)),
                child: Icon(icon, size: 18, color: C.inverse.of(context)),
              ),
              title: Text(title, style: TextStyle(color: C.text.of(context))),
              subtitle: Text(sub, style: TextStyle(color: C.text2.of(context), fontSize: 13)),
              trailing: const CupertinoListTileChevron(),
            );

        return CupertinoPageScaffold(
          child: CustomScrollView(slivers: [
            const CupertinoSliverNavigationBar(largeTitle: Text('Ayarlar'), previousPageTitle: 'Yaslar', border: null),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.paddingOf(context).bottom + 30),
              sliver: SliverList.list(children: [
                const SectionHeader('Görünüş'),
                Group(children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: SizedBox(
                      width: double.infinity,
                      child: CupertinoSlidingSegmentedControl<String>(
                        groupValue: store.themeMode.value,
                        backgroundColor: C.fill.of(context),
                        thumbColor: C.card2.of(context),
                        onValueChanged: (v) {
                          if (v != null) store.setTheme(v);
                        },
                        children: {
                          for (final e in const [
                            ('system', CupertinoIcons.device_phone_portrait, 'Telefon kimi'),
                            ('light', CupertinoIcons.sun_max, 'Açıq'),
                            ('dark', CupertinoIcons.moon, 'Qaranlıq'),
                          ])
                            e.$1: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Column(mainAxisSize: MainAxisSize.min, children: [
                                Icon(e.$2, size: 20, color: C.text.of(context)),
                                const SizedBox(height: 3),
                                Text(e.$3, style: TextStyle(fontSize: 13, color: C.text.of(context))),
                              ]),
                            ),
                        },
                      ),
                    ),
                  ),
                ]),
                const SectionHeader('Məlumatlar'),
                Group(indent: 62, children: [
                  row(CupertinoIcons.square_arrow_up, 'İxrac et (Export)', '${store.mourns.length} yas, $guests qeyd · .qiyascc fayl',
                      () => exportFlow(context, store.mourns, all: true)),
                  row(CupertinoIcons.square_arrow_down, 'İdxal et (Import)', 'Əvvəl ixrac olunmuş .qiyascc faylını seçin',
                      () => importFlow(context)),
                ]),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Text(
                    'Son ixrac: ${store.lastExport == null ? 'heç vaxt' : fmtDateTime(store.lastExport!)}.\n'
                    'Bütün məlumatlar yalnız bu telefonda saxlanılır. Telefon itsə və ya tətbiq silinsə məlumat da gedər. '
                    'Vaxtaşırı ixrac edib faylı etibarlı yerdə saxlayın.',
                    style: TextStyle(fontSize: 13, color: C.text2.of(context)),
                  ),
                ),
                const SectionHeader('Hesablama'),
                Group(children: [
                  CupertinoListTile(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    backgroundColor: C.card.of(context),
                    title: Text('Üçü, yeddisi, qırxı', style: TextStyle(color: C.text.of(context))),
                    subtitle: Text('Vəfat günü 1-ci gün sayılır: +2, +6, +39 gün',
                        style: TextStyle(color: C.text2.of(context), fontSize: 13)),
                  ),
                ]),
                if (store.mourns.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  BigButton('Bütün məlumatları sil', primary: false, icon: CupertinoIcons.trash, onTap: () async {
                    if (await confirm(context, 'Hamısı silinsin?',
                        'Bütün yaslar və qeydlər silinəcək. Əvvəlcə ixrac etməyiniz tövsiyə olunur.',
                        ok: 'Hamısını sil')) {
                      store.importReplace([]);
                      if (context.mounted) toast(context, 'Bütün məlumatlar silindi');
                    }
                  }),
                ],
                const SizedBox(height: 30),
                Center(child: Text('Yas Dəftəri 1.2', style: TextStyle(fontSize: 13, color: C.text3.of(context)))),
              ]),
            ),
          ]),
        );
      },
    );
  }
}
