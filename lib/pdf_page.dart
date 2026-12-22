// Qiyas CC

import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'backup.dart' show safeFileName;
import 'format.dart';
import 'models.dart';
import 'store.dart';
import 'ui.dart';

class PdfPage extends StatefulWidget {
  final String mournId;
  const PdfPage({super.key, required this.mournId});
  @override
  State<PdfPage> createState() => _PdfPageState();
}

class _PdfPageState extends State<PdfPage> {
  late String _sort = store.sort;
  late bool _group = store.sort == 'place';
  bool _summary = true;
  bool _busy = false;

  Future<void> _run(Mourn m, {required bool share}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final bytes = await buildMournPdf(m, sortKey: _sort, groupPlace: _group, placeSummary: _summary);
      final name = 'Yas-${safeFileName(m.name)}-${ymd(DateTime.now())}.pdf';
      if (share) {
        await Printing.sharePdf(bytes: bytes, filename: name);
      } else {
        await Printing.layoutPdf(onLayout: (_) async => bytes, name: name, format: PdfPageFormat.a4);
      }
    } catch (e) {
      if (mounted) await info(context, 'PDF yaradılmadı', '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = store.find(widget.mournId);
    if (m == null) return const CupertinoPageScaffold(child: SizedBox());
    Widget switchRow(String t, String sub, bool v, ValueChanged<bool> on) => CupertinoListTile(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          backgroundColor: C.card.of(context),
          title: Text(t, style: TextStyle(color: C.text.of(context))),
          subtitle: Text(sub, style: TextStyle(color: C.text2.of(context), fontSize: 13)),
          trailing: CupertinoSwitch(
            value: v,
            activeTrackColor: C.text.of(context),
            thumbColor: C.inverse.of(context),
            onChanged: on,
          ),
        );

    return CupertinoPageScaffold(
      child: CustomScrollView(slivers: [
        CupertinoSliverNavigationBar(largeTitle: const Text('PDF çıxar'), previousPageTitle: 'Geri', border: null),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.paddingOf(context).bottom + 30),
          sliver: SliverList.list(children: [
            Text('${m.name} · ${m.guests.length} nəfər · ${money(m.total)}',
                style: TextStyle(fontSize: 15, color: C.text2.of(context))),
            const SectionHeader('Sıralama'),
            Group(children: [
              for (final s in sorts)
                CupertinoListTile(
                  onTap: () => setState(() {
                    _sort = s.key;
                    if (s.key == 'place') _group = true;
                  }),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  backgroundColor: C.card.of(context),
                  backgroundColorActivated: C.fill.of(context),
                  title: Text(s.label, style: TextStyle(color: C.text.of(context))),
                  trailing: _sort == s.key
                      ? Icon(CupertinoIcons.checkmark_alt, color: C.text.of(context), size: 22)
                      : null,
                ),
            ]),
            const SectionHeader('Seçimlər'),
            Group(children: [
              switchRow('Kəndlərə görə qruplaşdır', 'Hər yer üçün ayrıca cəm', _group, (v) => setState(() => _group = v)),
              switchRow('Yerlər üzrə yekun cədvəli', 'Sonda hər kənddən nə qədər gəlib', _summary,
                  (v) => setState(() => _summary = v)),
            ]),
            const SizedBox(height: 14),
            if (_busy)
              const Padding(padding: EdgeInsets.all(16), child: CupertinoActivityIndicator())
            else ...[
              BigButton('PDF-ə bax / Çap et / Saxla',
                  icon: CupertinoIcons.doc_text, onTap: m.guests.isEmpty ? null : () => _run(m, share: false)),
              BigButton('PDF paylaş', primary: false,
                  icon: CupertinoIcons.share, onTap: m.guests.isEmpty ? null : () => _run(m, share: true)),
            ],
            if (m.guests.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text('Hələ qeyd yoxdur.', textAlign: TextAlign.center, style: TextStyle(color: C.text2.of(context))),
              ),
          ]),
        ),
      ]),
    );
  }
}

Future<Uint8List> buildMournPdf(Mourn m,
    {required String sortKey, required bool groupPlace, required bool placeSummary}) async {
  final regular = await rootBundle.load('assets/fonts/NotoSans-Regular.ttf');
  final bold = await rootBundle.load('assets/fonts/NotoSans-Bold.ttf');
  return Isolate.run(() => _renderPdf(m, sortKey, groupPlace, placeSummary, regular, bold));
}

Future<Uint8List> _renderPdf(Mourn m, String sortKey, bool groupPlace, bool placeSummary, ByteData regularData,
    ByteData boldData) async {
  final regular = pw.Font.ttf(regularData);
  final bold = pw.Font.ttf(boldData);
  final doc = pw.Document(
    title: 'Yas: ${m.name}',
    theme: pw.ThemeData.withFont(base: regular, bold: bold),
  );

  var sorted = sortGuests(m.guests, sortKey);
  if (groupPlace) sorted = stableByPlace(sorted);
  final d = m.death;
  final days = memorialDays(d);
  const grey = PdfColor.fromInt(0xFF555555);
  const light = PdfColor.fromInt(0xFFEDEDED);
  final small = pw.TextStyle(fontSize: 8.5, color: grey);
  final th = pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, letterSpacing: 0.4);
  final boldStyle = pw.TextStyle(fontWeight: pw.FontWeight.bold);

  pw.Widget cell(String t, {bool right = false, pw.TextStyle? style}) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
        child: pw.Text(t, textAlign: right ? pw.TextAlign.right : pw.TextAlign.left, style: style),
      );
  const bottomLine = pw.BoxDecoration(
      border: pw.Border(bottom: pw.BorderSide(color: PdfColor.fromInt(0xFFBBBBBB), width: 0.5)));

  var n = 0;
  pw.TableRow guestRow(Guest g) => pw.TableRow(decoration: bottomLine, children: [
        cell('${++n}', style: small),
        cell(g.name),
        cell(g.place.isEmpty ? '-' : g.place),
        cell(fmtDateTime(g.time), style: small),
        cell(money(g.amount), right: true),
      ]);

  pw.TableRow headRow() => pw.TableRow(
        decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(width: 1.2))),
        children: [
          cell('№', style: th),
          cell('AD SOYAD', style: th),
          cell('YER', style: th),
          cell('TARİX', style: th),
          cell('MƏBLƏĞ', style: th, right: true),
        ],
      );
  final rows = <pw.TableRow>[headRow()];
  if (groupPlace) {
    for (final gr in groupByPlace(sorted)) {
      rows.add(pw.TableRow(
        decoration: const pw.BoxDecoration(color: light, border: pw.Border(bottom: pw.BorderSide(width: 0.8))),
        children: [
          cell(''),
          cell(gr.place, style: boldStyle),
          cell('${gr.items.length} nəfər', style: boldStyle),
          cell(''),
          cell(money(gr.sum), right: true, style: boldStyle),
        ],
      ));
      rows.addAll(gr.items.map(guestRow));
    }
  } else {
    rows.addAll(sorted.map(guestRow));
  }
  rows.add(pw.TableRow(
    decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(width: 1.2))),
    children: [
      cell(''),
      cell('Cəmi', style: boldStyle),
      cell('${m.guests.length} nəfər', style: boldStyle),
      cell(''),
      cell(money(m.total), right: true, style: boldStyle),
    ],
  ));

  final widths = {
    0: pw.FixedColumnWidth(m.guests.length > 999 ? 34 : 26),
    1: const pw.FlexColumnWidth(3.2),
    2: const pw.FlexColumnWidth(2),
    3: const pw.FlexColumnWidth(1.9),
    4: const pw.FixedColumnWidth(72),
  };

  const chunk = 30;
  final headPages = <int>{};
  var tableDone = false;

  final content = <pw.Widget>[
    pw.Text(m.name, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
    pw.SizedBox(height: 2),
    pw.Text('Vəfat tarixi: ${fmtDate(d)}, ${weekdays[d.weekday]}', style: pw.TextStyle(fontSize: 10, color: grey)),
    pw.SizedBox(height: 8),
    pw.Row(children: [
      for (final x in days)
        pw.Expanded(
          child: pw.Container(
            margin: const pw.EdgeInsets.only(right: 6),
            padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.8), borderRadius: pw.BorderRadius.circular(5)),
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text(x.label, style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold)),
              pw.Text('${fmtDate(x.date)}, ${weekdays[x.date.weekday]}', style: const pw.TextStyle(fontSize: 9.5)),
            ]),
          ),
        ),
    ]),
    pw.SizedBox(height: 10),
    pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: pw.BoxDecoration(border: pw.Border.all(width: 1.6), borderRadius: pw.BorderRadius.circular(7)),
      child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.Text('Ümumi yazılan, ${m.guests.length} nəfər', style: const pw.TextStyle(fontSize: 11)),
        pw.Text(money(m.total), style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
      ]),
    ),
    pw.SizedBox(height: 12),
    for (var i = 0; i < rows.length; i += chunk)
      pw.Table(columnWidths: widths, children: rows.sublist(i, min(i + chunk, rows.length))),
    pw.Builder(builder: (_) {
      tableDone = true;
      return pw.SizedBox();
    }),
  ];

  if (placeSummary && m.guests.isNotEmpty) {
    final groups = groupByPlace(stableByPlace(m.guests))
      ..sort((a, b) {
        final c = b.sum.compareTo(a.sum);
        return c != 0 ? c : azCompare(a.place, b.place);
      });
    content.addAll([
      pw.SizedBox(height: 18),
      pw.Text('Yerlər üzrə yekun', style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 4),
      pw.Table(
        columnWidths: const {0: pw.FlexColumnWidth(4), 1: pw.FixedColumnWidth(60), 2: pw.FixedColumnWidth(80)},
        children: [
          pw.TableRow(
            decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(width: 1.2))),
            children: [cell('YER', style: th), cell('NƏFƏR', style: th, right: true), cell('MƏBLƏĞ', style: th, right: true)],
          ),
          for (final g in groups)
            pw.TableRow(decoration: bottomLine, children: [
              cell(g.place),
              cell('${g.items.length}', right: true),
              cell(money(g.sum), right: true),
            ]),
          pw.TableRow(
            decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(width: 1.2))),
            children: [
              cell('Cəmi', style: boldStyle),
              cell('${m.guests.length}', right: true, style: boldStyle),
              cell(money(m.total), right: true, style: boldStyle),
            ],
          ),
        ],
      ),
    ]);
  }

  final generated = fmtDateTime(DateTime.now().millisecondsSinceEpoch);
  doc.addPage(pw.MultiPage(
    maxPages: 10000,
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.fromLTRB(34, 34, 34, 30),
    header: (ctx) {
      if (!tableDone && ctx.pageNumber > 1) headPages.add(ctx.pageNumber);
      if (!headPages.contains(ctx.pageNumber)) return pw.SizedBox();
      return pw.Table(columnWidths: widths, children: [headRow()]);
    },
    footer: (ctx) => pw.Container(
      margin: const pw.EdgeInsets.only(top: 8),
      child: pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.Text('Sıralama: ${sortLabel(sortKey)}${groupPlace ? ', kəndlərə görə' : ''} · Hazırlanıb: $generated',
            style: small),
        pw.Text('Səhifə ${ctx.pageNumber} / ${ctx.pagesCount}', style: small),
      ]),
    ),
    build: (_) => content,
  ));
  return doc.save();
}
