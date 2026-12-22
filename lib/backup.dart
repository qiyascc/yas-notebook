// Qiyas CC

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'models.dart';
import 'store.dart';
import 'ui.dart';

String safeFileName(String s) => s.replaceAll(RegExp(r'[\\/:*?"<>|\s]+'), '-');

Future<void> exportFlow(BuildContext context, List<Mourn> list, {bool all = false}) async {
  final name = '${all ? 'yas-defteri' : 'yas-${safeFileName(list.first.name)}'}-${ymd(DateTime.now())}.${Store.exportExt}';
  final bytes = Uint8List.fromList(utf8.encode(store.exportJson(list)));
  final guests = list.fold<int>(0, (s, m) => s + m.guests.length);

  final how = await showCupertinoModalPopup<String>(
    context: context,
    builder: (ctx) => CupertinoActionSheet(
      title: const Text('İxrac et'),
      message: Text('${list.length} yas, $guests qeyd\n$name'),
      actions: [
        CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(ctx, 'save'), child: const Text('Telefona fayl kimi saxla')),
        CupertinoActionSheetAction(
            onPressed: () => Navigator.pop(ctx, 'share'), child: const Text('Paylaş (WhatsApp, Drive...)')),
      ],
      cancelButton: CupertinoActionSheetAction(onPressed: () => Navigator.pop(ctx), child: const Text('Ləğv et')),
    ),
  );
  if (how == null || !context.mounted) return;

  try {
    if (how == 'save') {
      final uri = await FilePicker.saveFile(
        fileName: name,
        bytes: bytes,
        mimeType: 'application/octet-stream',
        dialogTitle: 'Faylı saxla',
      );
      if (uri == null) return;
    } else {
      final dir = await getTemporaryDirectory();
      final f = File('${dir.path}/$name');
      await f.writeAsBytes(bytes, flush: true);
      final r = await SharePlus.instance.share(ShareParams(
        files: [XFile(f.path, mimeType: 'application/octet-stream', name: name)],
        subject: name,
      ));
      if (r.status == ShareResultStatus.dismissed) return;
    }
    store.lastExport = DateTime.now().millisecondsSinceEpoch;
    store.changed();
    if (context.mounted) toast(context, 'İxrac olundu');
  } catch (e) {
    if (context.mounted) await info(context, 'İxrac alınmadı', '$e');
  }
}

Future<void> importFlow(BuildContext context) async {
  List<Mourn> incoming;
  try {
    final files = await FilePicker.pickFiles(type: FileType.any, dialogTitle: '.qiyascc faylını seçin');
    if (files.isEmpty) return;
    final bytes = await files.first.readAsBytes();
    incoming = Store.parseImport(utf8.decode(bytes, allowMalformed: true));
  } catch (_) {
    if (context.mounted) {
      await info(context, 'Fayl oxunmadı', 'Bu fayl Yas Dəftəri ixrac faylı (.qiyascc) deyil və ya zədələnib.');
    }
    return;
  }
  if (!context.mounted) return;
  if (incoming.isEmpty) {
    await info(context, 'Faylda yas tapılmadı', '');
    return;
  }
  final gc = incoming.fold<int>(0, (s, m) => s + m.guests.length);

  var mode = 'replace';
  if (store.mourns.isNotEmpty) {
    final r = await showCupertinoDialog<String>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('İdxal'),
        content: Text('Faylda ${incoming.length} yas, $gc qeyd var. Mövcud məlumatlarla nə edilsin?'),
        actions: [
          CupertinoDialogAction(
              isDefaultAction: true, onPressed: () => Navigator.pop(ctx, 'merge'), child: const Text('Birləşdir (tövsiyə)')),
          CupertinoDialogAction(
              isDestructiveAction: true, onPressed: () => Navigator.pop(ctx, 'replace'), child: const Text('Hamısını əvəz et')),
          CupertinoDialogAction(onPressed: () => Navigator.pop(ctx), child: const Text('Ləğv et')),
        ],
      ),
    );
    if (r == null) return;
    mode = r;
  }
  if (mode == 'merge') {
    store.importMerge(incoming);
  } else {
    store.importReplace(incoming);
  }
  if (context.mounted) toast(context, 'İdxal olundu: ${incoming.length} yas, $gc qeyd');
}
