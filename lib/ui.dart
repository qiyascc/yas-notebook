// Qiyas CC

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import 'format.dart';
import 'models.dart';

class C {
  static const bg = CupertinoDynamicColor.withBrightness(color: Color(0xFFF2F2F7), darkColor: Color(0xFF000000));
  static const card = CupertinoDynamicColor.withBrightness(color: Color(0xFFFFFFFF), darkColor: Color(0xFF1C1C1E));
  static const card2 = CupertinoDynamicColor.withBrightness(color: Color(0xFFFFFFFF), darkColor: Color(0xFF2C2C2E));
  static const text = CupertinoDynamicColor.withBrightness(color: Color(0xFF000000), darkColor: Color(0xFFFFFFFF));
  static const inverse = CupertinoDynamicColor.withBrightness(color: Color(0xFFFFFFFF), darkColor: Color(0xFF000000));
  static const text2 = CupertinoDynamicColor.withBrightness(color: Color(0xFF6C6C70), darkColor: Color(0xFF98989F));
  static const text3 = CupertinoDynamicColor.withBrightness(color: Color(0xFFA1A1A6), darkColor: Color(0xFF636366));
  static const fill = CupertinoDynamicColor.withBrightness(color: Color(0x1F767680), darkColor: Color(0x3D767680));
  static const sep = CupertinoDynamicColor.withBrightness(color: Color(0x2E3C3C43), darkColor: Color(0x99545458));
  static const sheet = CupertinoDynamicColor.withBrightness(color: Color(0xFFF2F2F7), darkColor: Color(0xFF1C1C1E));
}

extension R on Color {
  Color of(BuildContext c) => CupertinoDynamicColor.resolve(this, c);
}

const tabular = [FontFeature.tabularFigures()];

class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  const Pressable({super.key, required this.child, this.onTap, this.scale = 0.975});
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                widget.onTap!();
              },
        child: AnimatedScale(
          scale: _down ? widget.scale : 1,
          duration: const Duration(milliseconds: 120),
          child: widget.child,
        ),
      );
}

class Fab extends StatelessWidget {
  final VoidCallback onTap;
  final String label;
  const Fab({super.key, required this.onTap, required this.label});
  @override
  Widget build(BuildContext context) => Positioned(
        left: 0,
        right: 0,
        bottom: MediaQuery.paddingOf(context).bottom + 20,
        child: Center(
          child: Pressable(
            scale: 0.94,
            onTap: onTap,
            child: Container(
              height: 56,
              padding: const EdgeInsets.only(left: 18, right: 24),
              decoration: BoxDecoration(
                color: C.text.of(context),
                borderRadius: BorderRadius.circular(28),
                boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 20, offset: Offset(0, 6))],
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(CupertinoIcons.add, color: C.inverse.of(context), size: 26),
                const SizedBox(width: 8),
                Text(label,
                    style: TextStyle(color: C.inverse.of(context), fontSize: 17, fontWeight: FontWeight.w700)),
              ]),
            ),
          ),
        ),
      );
}

class InputBox extends StatelessWidget {
  final String label;
  final Widget child;
  final Widget? trailing;
  final VoidCallback? onTap;
  const InputBox({super.key, required this.label, required this.child, this.trailing, this.onTap});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(label,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: C.text2.of(context))),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 54),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(color: C.card2.of(context), borderRadius: BorderRadius.circular(12)),
              child: Row(children: [Expanded(child: child), ?trailing]),
            ),
          ),
        ]),
      );
}

class BigButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool primary;
  final IconData? icon;
  const BigButton(this.label, {super.key, this.onTap, this.primary = true, this.icon});
  @override
  Widget build(BuildContext context) {
    final fg = primary ? C.inverse.of(context) : C.text.of(context);
    return Opacity(
      opacity: onTap == null ? 0.35 : 1,
      child: Pressable(
        onTap: onTap,
        scale: 0.98,
        child: Container(
          height: 52,
          margin: const EdgeInsets.only(top: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: primary ? C.text.of(context) : C.card2.of(context),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[Icon(icon, color: fg, size: 20), const SizedBox(width: 8)],
            Text(label, style: TextStyle(color: fg, fontSize: 17, fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }
}

class Group extends StatelessWidget {
  final List<Widget> children;
  final double indent;
  final Color? color;
  const Group({super.key, required this.children, this.indent = 16, this.color});
  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        items.add(Container(
          height: 0.5,
          margin: EdgeInsets.only(left: indent),
          color: C.sep.of(context),
        ));
      }
      items.add(children[i]);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        color: (color ?? C.card).of(context),
        child: Column(mainAxisSize: MainAxisSize.min, children: items),
      ),
    );
  }
}

List<Widget> groupRows(List<Widget> children, {double indent = 16}) => [
      for (var i = 0; i < children.length; i++)
        _GroupRow(first: i == 0, last: i == children.length - 1, indent: indent, child: children[i]),
    ];

class _GroupRow extends StatelessWidget {
  final Widget child;
  final bool first, last;
  final double indent;
  const _GroupRow({required this.child, required this.first, required this.last, required this.indent});
  @override
  Widget build(BuildContext context) {
    const r = Radius.circular(12);
    return ClipRRect(
      borderRadius: BorderRadius.vertical(top: first ? r : Radius.zero, bottom: last ? r : Radius.zero),
      child: Container(
        color: C.card.of(context),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (!first) Container(height: 0.5, margin: EdgeInsets.only(left: indent), color: C.sep.of(context)),
          child,
        ]),
      ),
    );
  }
}

class CircleButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double turns;
  const CircleButton({super.key, required this.icon, required this.label, required this.onTap, this.turns = 0});
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: Pressable(
          onTap: onTap,
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: C.fill.of(context), shape: BoxShape.circle),
            child: AnimatedRotation(
              turns: turns,
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              child: Icon(icon, size: 19, color: C.text.of(context)),
            ),
          ),
        ),
      );
}

class SectionHeader extends StatelessWidget {
  final String left;
  final String? right;
  final bool strong;
  const SectionHeader(this.left, {super.key, this.right, this.strong = false});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 7),
        child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
          Expanded(
            child: Text(strong ? left : left.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: strong
                    ? TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: C.text.of(context))
                    : TextStyle(fontSize: 13, color: C.text2.of(context), letterSpacing: 0.3)),
          ),
          if (right != null)
            Text(right!, style: TextStyle(fontSize: 13, color: C.text2.of(context), fontFeatures: tabular)),
        ]),
      );
}

class FieldRow extends StatelessWidget {
  final String label;
  final Widget child;
  final Widget? suffix;
  const FieldRow({super.key, required this.label, required this.child, this.suffix});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(children: [
            SizedBox(width: 100, child: Text(label, style: TextStyle(fontSize: 16, color: C.text.of(context)))),
            Expanded(child: child),
            ?suffix,
          ]),
        ),
      );
}

class PlainField extends StatelessWidget {
  final TextEditingController controller;
  final String placeholder;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final TextInputAction? action;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final TextCapitalization caps;
  final TextStyle? style;
  final bool autofocus;
  const PlainField({
    super.key,
    required this.controller,
    required this.placeholder,
    this.focusNode,
    this.keyboardType,
    this.action,
    this.onSubmitted,
    this.onChanged,
    this.caps = TextCapitalization.words,
    this.style,
    this.autofocus = false,
  });
  @override
  Widget build(BuildContext context) => CupertinoTextField(
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        placeholder: placeholder,
        placeholderStyle: TextStyle(color: C.text3.of(context), fontSize: 17),
        keyboardType: keyboardType,
        textInputAction: action,
        textCapitalization: caps,
        onSubmitted: onSubmitted,
        onChanged: onChanged,
        decoration: null,
        padding: const EdgeInsets.symmetric(vertical: 14),
        style: style ?? TextStyle(fontSize: 17, color: C.text.of(context)),
        clearButtonMode: OverlayVisibilityMode.editing,
      );
}

class DayChips extends StatelessWidget {
  final DateTime death;
  final bool showYear;
  final bool onCard;
  const DayChips({super.key, required this.death, this.showYear = false, this.onCard = true});

  @override
  Widget build(BuildContext context) {
    final days = memorialDays(death);
    final t = today();
    var nextMarked = false;
    final chips = <Widget>[];
    for (final d in days) {
      final diff = daysBetween(t, d.date);
      final isToday = diff == 0, isPast = diff < 0;
      var isNext = false;
      if (!isPast && !nextMarked) {
        isNext = !isToday;
        nextMarked = true;
      }
      final fg = isToday ? C.inverse.of(context) : C.text.of(context);
      final fg2 = isToday ? C.inverse.of(context).withValues(alpha: 0.75) : C.text2.of(context);
      final rel = isToday
          ? 'Bu gün'
          : isPast
              ? weekdays[d.date.weekday]
              : diff == 1
                  ? 'Sabah'
                  : '$diff gün qalıb';
      chips.add(Expanded(
        child: Opacity(
          opacity: isPast ? 0.45 : 1,
          child: Container(
            padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
            decoration: BoxDecoration(
              color: isToday ? C.text.of(context) : (onCard ? C.fill : C.card).of(context),
              borderRadius: BorderRadius.circular(10),
              border: isNext ? Border.all(color: C.text.of(context), width: 1.5) : null,
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(d.label.toUpperCase(),
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg2, letterSpacing: 0.4)),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                    fmtDateShort(d.date) + (showYear || d.date.year != t.year ? ' ${d.date.year}' : ''),
                    maxLines: 1,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: fg)),
              ),
              Text(rel, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: fg2)),
            ]),
          ),
        ),
      ));
      if (chips.length < 5) chips.add(const SizedBox(width: 8));
    }
    if (chips.isNotEmpty && chips.last is SizedBox) chips.removeLast();
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: chips);
  }
}

class Avatar extends StatelessWidget {
  final String name;
  const Avatar(this.name, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: C.fill.of(context), shape: BoxShape.circle),
        child: Text(initials(name),
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: C.text.of(context))),
      );
}

class GuestTile extends StatelessWidget {
  final Guest g;
  final bool showPlace;
  final String? mourn;
  final VoidCallback onTap;
  const GuestTile(this.g, {super.key, this.showPlace = true, this.mourn, required this.onTap});
  @override
  Widget build(BuildContext context) => CupertinoListTile(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        backgroundColor: C.card.of(context),
        backgroundColorActivated: C.fill.of(context),
        leading: Avatar(g.name),
        leadingSize: 36,
        title: Text(g.name, style: TextStyle(fontSize: 17, color: C.text.of(context))),
        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (mourn != null)
            Text('Yas: $mourn',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: C.text.of(context))),
          Text(
            '${showPlace && g.place.isNotEmpty ? '${g.place} · ' : ''}${fmtDateTime(g.time)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 14, color: C.text2.of(context)),
          ),
        ]),
        trailing: Text(money(g.amount),
            style: TextStyle(
                fontSize: 17, fontWeight: FontWeight.w600, color: C.text.of(context), fontFeatures: tabular)),
      );
}

Future<T?> showSheet<T>(BuildContext context, WidgetBuilder builder) => showCupertinoModalPopup<T>(
      context: context,
      builder: (ctx) => _SheetFrame(child: builder(ctx)),
    );

class _SheetFrame extends StatelessWidget {
  final Widget child;
  const _SheetFrame({required this.child});
  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(maxHeight: (mq.size.height - mq.viewInsets.bottom) * 0.92, maxWidth: 600),
        decoration: BoxDecoration(
          color: C.sheet.of(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
        ),
        child: SafeArea(
          top: false,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 36,
              height: 5,
              margin: const EdgeInsets.only(top: 6),
              decoration: BoxDecoration(color: C.text3.of(context).withValues(alpha: 0.5), borderRadius: BorderRadius.circular(3)),
            ),
            Flexible(child: child),
          ]),
        ),
      ),
    );
  }
}

class SheetHeader extends StatelessWidget {
  final String title;
  final String? left, right;
  final VoidCallback? onLeft, onRight;
  const SheetHeader({super.key, required this.title, this.left, this.right, this.onLeft, this.onRight});
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 52,
        child: Row(children: [
          SizedBox(
            width: 96,
            child: left == null
                ? null
                : CupertinoButton(
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                    onPressed: onLeft ?? () => Navigator.pop(context),
                    child: Text(left!, style: TextStyle(color: C.text.of(context), fontSize: 17)),
                  ),
          ),
          Expanded(
            child: Text(title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: C.text.of(context))),
          ),
          SizedBox(
            width: 96,
            child: right == null
                ? null
                : CupertinoButton(
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerRight,
                    onPressed: onRight,
                    child: Text(right!,
                        style: TextStyle(
                            color: C.text.of(context).withValues(alpha: onRight == null ? 0.3 : 1),
                            fontSize: 17,
                            fontWeight: FontWeight.w600)),
                  ),
          ),
        ]),
      );
}

Future<bool> confirm(BuildContext context, String title, String msg, {String ok = 'Sil'}) async {
  final r = await showCupertinoDialog<bool>(
    context: context,
    builder: (ctx) => CupertinoAlertDialog(
      title: Text(title),
      content: Text(msg),
      actions: [
        CupertinoDialogAction(onPressed: () => Navigator.pop(ctx, false), child: const Text('Ləğv et')),
        CupertinoDialogAction(isDestructiveAction: true, onPressed: () => Navigator.pop(ctx, true), child: Text(ok)),
      ],
    ),
  );
  return r ?? false;
}

Future<void> info(BuildContext context, String title, String msg) => showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(title),
        content: msg.isEmpty ? null : Text(msg),
        actions: [CupertinoDialogAction(isDefaultAction: true, onPressed: () => Navigator.pop(ctx), child: const Text('Oldu'))],
      ),
    );

OverlayEntry? _toastEntry;
void toast(BuildContext context, String msg) {
  _toastEntry?.remove();
  _toastEntry = null;
  final overlay = Overlay.of(context, rootOverlay: true);
  final entry = OverlayEntry(
    builder: (ctx) => Positioned(
      left: 24,
      right: 24,
      bottom: MediaQuery.paddingOf(ctx).bottom + 100,
      child: IgnorePointer(
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 200),
            builder: (c, v, child) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 12 * (1 - v)), child: child)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              decoration: BoxDecoration(color: C.text.of(ctx), borderRadius: BorderRadius.circular(22)),
              child: Text(msg,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: C.inverse.of(ctx), fontSize: 15, fontWeight: FontWeight.w500, decoration: TextDecoration.none)),
            ),
          ),
        ),
      ),
    ),
  );
  _toastEntry = entry;
  overlay.insert(entry);
  Future.delayed(const Duration(milliseconds: 2200), () {
    if (_toastEntry == entry) {
      entry.remove();
      _toastEntry = null;
    }
  });
}

Future<DateTime?> pickDate(BuildContext context, DateTime initial, {bool withTime = false}) {
  var value = initial;
  return showCupertinoModalPopup<DateTime>(
    context: context,
    builder: (ctx) => Container(
      decoration: BoxDecoration(
        color: C.sheet.of(ctx),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
      ),
      child: SafeArea(
        top: false,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SheetHeader(
              title: withTime ? 'Tarix və saat' : 'Vəfat tarixi',
              left: 'Ləğv et',
              right: 'Hazır',
              onRight: () => Navigator.pop(ctx, value),
            ),
          ),
          SizedBox(
            height: 230,
            child: CupertinoDatePicker(
              mode: withTime ? CupertinoDatePickerMode.dateAndTime : CupertinoDatePickerMode.date,
              initialDateTime: initial,
              maximumDate: withTime ? null : DateTime.now().add(const Duration(days: 1)),
              use24hFormat: true,
              dateOrder: DatePickerDateOrder.dmy,
              onDateTimeChanged: (d) => value = d,
            ),
          ),
        ]),
      ),
    ),
  );
}
