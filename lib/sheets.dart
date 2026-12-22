// Qiyas CC

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import 'format.dart';
import 'models.dart';
import 'store.dart';
import 'ui.dart';

TextStyle _inputStyle(BuildContext c, {double size = 18, FontWeight w = FontWeight.w500}) =>
    TextStyle(fontSize: size, fontWeight: w, color: C.text.of(c));

Future<String?> showMournSheet(BuildContext context, {Mourn? edit}) =>
    showSheet<String>(context, (_) => _MournForm(edit: edit));

class _MournForm extends StatefulWidget {
  final Mourn? edit;
  const _MournForm({this.edit});
  @override
  State<_MournForm> createState() => _MournFormState();
}

class _MournFormState extends State<_MournForm> {
  late final _name = TextEditingController(text: widget.edit?.name ?? '');
  late DateTime _date = widget.edit?.death ?? today();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _ok => _name.text.trim().isNotEmpty;

  void _submit() {
    if (!_ok) return;
    final name = _name.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    final e = widget.edit;
    if (e != null) {
      e
        ..name = name
        ..deathDate = ymd(_date);
      store.changed();
      Navigator.pop(context);
      toast(context, 'Yadda saxlandı');
    } else {
      final m = Mourn(id: newId(), name: name, deathDate: ymd(_date), createdAt: DateTime.now().millisecondsSinceEpoch);
      store.mourns.add(m);
      store.changed();
      HapticFeedback.mediumImpact();
      Navigator.pop(context, m.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final edit = widget.edit != null;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        SheetHeader(title: edit ? 'Yası düzəlt' : 'Yeni yas', left: 'Ləğv et'),
        const SizedBox(height: 4),
        InputBox(
          label: 'Mərhumun adı və soyadı',
          child: PlainField(
            controller: _name,
            placeholder: 'Məs. Həsən Əliyev',
            autofocus: !edit,
            action: TextInputAction.done,
            style: _inputStyle(context),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => FocusScope.of(context).unfocus(),
          ),
        ),
        InputBox(
          label: 'Vəfat tarixi',
          onTap: () async {
            FocusScope.of(context).unfocus();
            final d = await pickDate(context, _date);
            if (d != null) setState(() => _date = dayOnly(d));
          },
          trailing: Text('Dəyiş',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: C.text.of(context), decoration: TextDecoration.underline)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 15),
            child: Row(children: [
              Icon(CupertinoIcons.calendar, size: 20, color: C.text2.of(context)),
              const SizedBox(width: 10),
              Flexible(child: Text('${fmtDate(_date)}, ${weekdays[_date.weekday]}', style: _inputStyle(context))),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 6),
          child: Text('Xüsusi günlər (avtomatik hesablanır)',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: C.text2.of(context))),
        ),
        DayChips(death: _date),
        const SizedBox(height: 10),
        BigButton(edit ? 'Yadda saxla' : 'Yası yarat', onTap: _ok ? _submit : null),
        if (!_ok)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('Davam etmək üçün mərhumun adını yazın.',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: C.text2.of(context))),
          ),
      ]),
    );
  }
}

Future<void> showGuestSheet(BuildContext context, Mourn m, {Guest? edit}) =>
    showSheet<void>(context, (_) => _GuestForm(m: m, edit: edit));

class _GuestForm extends StatefulWidget {
  final Mourn m;
  final Guest? edit;
  const _GuestForm({required this.m, this.edit});
  @override
  State<_GuestForm> createState() => _GuestFormState();
}

class _GuestFormState extends State<_GuestForm> {
  late final _name = TextEditingController(text: widget.edit?.name ?? '');
  late final _place = TextEditingController(text: widget.edit?.place ?? '');
  late final _amount = TextEditingController(text: widget.edit == null ? '' : _amountText(widget.edit!.amount));
  final _nameF = FocusNode(), _placeF = FocusNode(), _amountF = FocusNode();
  late int _time = widget.edit?.time ?? DateTime.now().millisecondsSinceEpoch;
  late final List<String> _places = store.allPlaces()..sort(azCompare);
  String? _lastAdded;
  int _sessionCount = 0;
  double _sessionSum = 0;

  static String _amountText(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2).replaceAll('.', ',');

  bool get _ok => _name.text.trim().isNotEmpty && parseAmount(_amount.text) != null;

  @override
  void initState() {
    super.initState();
    _placeF.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    for (final c in [_name, _place, _amount]) {
      c.dispose();
    }
    for (final f in [_nameF, _placeF, _amountF]) {
      f.dispose();
    }
    super.dispose();
  }

  List<String> get _suggestions {
    final typed = azLower(_place.text.trim());
    final q = searchKey(typed);
    final list = _places.where((p) {
      return azLower(p) != typed && searchKey(p).contains(q);
    }).toList();
    if (q.isNotEmpty) {
      list.sort((a, b) {
        final sa = searchKey(a).startsWith(q) ? 0 : 1, sb = searchKey(b).startsWith(q) ? 0 : 1;
        return sa != sb ? sa - sb : azCompare(a, b);
      });
    }
    return list.take(15).toList();
  }

  String? get _missing {
    if (_name.text.trim().isEmpty) return 'Ad və soyadı yazın.';
    if (_amount.text.trim().isEmpty) return 'Məbləği yazın.';
    if (parseAmount(_amount.text) == null) return 'Məbləğ düzgün deyil (məs. 50 və ya 20,5).';
    return null;
  }

  void _submit() {
    if (!_ok) {
      (_name.text.trim().isEmpty ? _nameF : _amountF).requestFocus();
      return;
    }
    final name = _name.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    final place = _place.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    final amount = parseAmount(_amount.text)!;
    final e = widget.edit;
    if (e != null) {
      e
        ..name = name
        ..place = place
        ..amount = amount
        ..time = _time;
      store.changed();
      Navigator.pop(context);
      toast(context, 'Yadda saxlandı');
      return;
    }
    widget.m.guests.add(Guest(
      id: newId(),
      name: name,
      place: place,
      amount: amount,
      time: DateTime.now().millisecondsSinceEpoch,
    ));
    store.changed();
    HapticFeedback.lightImpact();
    setState(() {
      _lastAdded = '$name — ${money(amount)}';
      _sessionCount++;
      _sessionSum += amount;
      if (place.isNotEmpty && !_places.any((p) => azLower(p) == azLower(place))) {
        _places
          ..add(place)
          ..sort(azCompare);
      }
      _name.clear();
      _amount.clear();
    });
    _nameF.requestFocus();
  }

  Future<void> _delete() async {
    final g = widget.edit!;
    if (await confirm(context, 'Qeyd silinsin?', '${g.name} — ${money(g.amount)}')) {
      widget.m.guests.removeWhere((x) => x.id == g.id);
      store.changed();
      if (mounted) {
        Navigator.pop(context);
        toast(context, 'Silindi');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final edit = widget.edit != null;
    final sugg = _placeF.hasFocus ? _suggestions : const <String>[];
    final done = _sessionCount > 0;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        SheetHeader(
          title: edit ? 'Qeydi düzəlt' : 'Gələn əlavə et',
          left: edit ? 'Ləğv et' : (done ? 'Bitir' : 'Ləğv et'),
        ),
        if (_lastAdded != null)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: C.text.of(context), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [
              Icon(CupertinoIcons.checkmark_alt_circle_fill, color: C.inverse.of(context), size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('$_lastAdded yazıldı',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: C.inverse.of(context), fontSize: 15, fontWeight: FontWeight.w600)),
                  Text('İndi növbəti şəxsi yazın. Bu dəfə: $_sessionCount nəfər, ${money(_sessionSum)}',
                      style: TextStyle(color: C.inverse.of(context).withValues(alpha: 0.75), fontSize: 13)),
                ]),
              ),
            ]),
          ),
        InputBox(
          label: 'Ad və soyad',
          child: PlainField(
            controller: _name,
            focusNode: _nameF,
            autofocus: !edit,
            placeholder: 'Məs. Əli Məmmədov',
            action: TextInputAction.next,
            style: _inputStyle(context),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _placeF.requestFocus(),
          ),
        ),
        InputBox(
          label: 'Haradan gəlib (kənd / şəhər)',
          child: PlainField(
            controller: _place,
            focusNode: _placeF,
            placeholder: 'Məs. Quba (boş qala bilər)',
            action: TextInputAction.next,
            style: _inputStyle(context),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _amountF.requestFocus(),
          ),
        ),
        if (sugg.isNotEmpty)
          Container(
            height: 38,
            margin: const EdgeInsets.only(bottom: 14),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: sugg.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => Pressable(
                onTap: () {
                  _place.text = sugg[i];
                  _place.selection = TextSelection.collapsed(offset: sugg[i].length);
                  _amountF.requestFocus();
                  setState(() {});
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: C.card2.of(context),
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(color: C.sep.of(context)),
                  ),
                  child: Text(sugg[i], style: TextStyle(fontSize: 15, color: C.text.of(context))),
                ),
              ),
            ),
          ),
        InputBox(
          label: 'Yazdırdığı pul',
          trailing: Text('AZN', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: C.text2.of(context))),
          child: PlainField(
            controller: _amount,
            focusNode: _amountF,
            placeholder: '0',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            action: TextInputAction.done,
            caps: TextCapitalization.none,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: C.text.of(context), fontFeatures: tabular),
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
          ),
        ),
        if (edit)
          InputBox(
            label: 'Gəlmə vaxtı',
            onTap: () async {
              FocusScope.of(context).unfocus();
              final d = await pickDate(context, DateTime.fromMillisecondsSinceEpoch(_time), withTime: true);
              if (d != null) setState(() => _time = d.millisecondsSinceEpoch);
            },
            trailing: Text('Dəyiş',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: C.text.of(context), decoration: TextDecoration.underline)),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Text(fmtDateTime(_time), style: _inputStyle(context)),
            ),
          ),
        BigButton(edit ? 'Yadda saxla' : 'Əlavə et', onTap: _ok ? _submit : null),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            _missing ??
                (edit
                    ? ''
                    : done
                        ? 'Hamısını yazıb bitirəndə yuxarıda «Bitir» basın.'
                        : 'Gəlmə vaxtı avtomatik yazılır.'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: C.text2.of(context)),
          ),
        ),
        if (edit) BigButton('Bu qeydi sil', primary: false, icon: CupertinoIcons.trash, onTap: _delete),
      ]),
    );
  }
}
