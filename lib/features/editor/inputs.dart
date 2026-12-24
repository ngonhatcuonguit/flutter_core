import 'package:flutter/material.dart';
import '../../core/localization.dart';
import '../../core/ui.dart';
import '../../data/scenario.dart';

Widget keyboardDismiss(BuildContext context) => TextButton(
  key: const Key('dismiss-keyboard'),
  onPressed: () => FocusManager.instance.primaryFocus?.unfocus(),
  child: Text(MaterialLocalizations.of(context).okButtonLabel),
);

enum InputKind { text, code, amount, percent, day, timestamp, aliases }

String narrow(String text) => String.fromCharCodes(
  text.trim().runes.map((r) => r >= 0xff01 && r <= 0xff5e ? r - 0xfee0 : r),
);

// Local calendar components, never converted to the time zone of the device.
String? calendarValue(String input, {required bool withTime}) {
  final value = narrow(input)
      .replaceAll('　', ' ')
      .replaceAll(RegExp(r'[年/月]'), '-')
      .replaceAll('日', ' ')
      .replaceAll(RegExp(r'[時分]'), ':')
      .replaceAll('秒', '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  final parts = RegExp(
    r'^(\d{4})-(\d{1,2})-(\d{1,2})(?:[ T](\d{1,2}):(\d{1,2})(?::(\d{1,2})?)?(?:\+09:00)?)?$',
  ).firstMatch(value);
  if (parts == null || withTime != (parts[4] != null)) return null;
  String two(int i) => (parts[i] ?? '0').padLeft(2, '0');
  final day = '${parts[1]}-${two(2)}-${two(3)}';
  if (!validDate(day) || parts[1] == '0000') return null;
  if (!withTime) return day;
  final iso = '${day}T${two(4)}:${two(5)}:${two(6)}+09:00';
  return validJst(iso) ? iso : null;
}

int? japaneseInteger(String input) {
  final v = narrow(input).replaceFirst(RegExp(r'\s*円$'), '');
  if (!RegExp(r'^(?:\d{1,9}|\d{1,3}(?:,\d{3}){1,2})$').hasMatch(v)) return null;
  return int.tryParse(v.replaceAll(',', ''));
}

int? percentBps(String input) {
  final match = RegExp(
    r'^(\d{1,3})(?:\.(\d{1,2}))?\s*%?$',
  ).firstMatch(narrow(input));
  if (match == null) return null;
  final value =
      int.parse(match[1]!) * 100 + int.parse((match[2] ?? '').padRight(2, '0'));
  return value <= 10000 ? value : null;
}

List<String> splitAliases(String text) => text
    .split(RegExp(r'[,、，;；\n]'))
    .map((item) => item.trim())
    .where((item) => item.isNotEmpty)
    .toSet()
    .toList();

String _display(dynamic v, InputKind type) => switch (type) {
  InputKind.timestamp =>
    v.toString().split('+').first.replaceAll('T', ' ').replaceAll('-', '/'),
  InputKind.day => v.toString().replaceAll('-', '/'),
  InputKind.aliases => (v as List).join('、'),
  InputKind.percent => rate(v as int),
  _ => v.toString(),
};

/// Text stays with the platform IME. Convert only a copy for the draft.
class EditInput extends StatefulWidget {
  const EditInput(
    this.map,
    this.property,
    this.caption, {
    required this.name,
    this.kind = InputKind.text,
    this.limit = 40,
    this.optional = false,
    this.defaultName,
    this.multiline = false,
    this.onEdited,
    this.check,
    super.key,
  });
  final Json map;
  final String? defaultName;
  final String property, caption, name;
  final InputKind kind;
  final int limit;
  final bool optional, multiline;
  final VoidCallback? onEdited;
  final String? Function()? check;
  @override
  State<EditInput> createState() => _EditInputState();
}

class _EditInputState extends State<EditInput> {
  late final controller = TextEditingController(
    text: _display(
      widget.map[widget.property] ?? widget.defaultName,
      widget.kind,
    ),
  );
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  dynamic parse(String raw) => switch (widget.kind) {
    InputKind.amount => japaneseInteger(raw),
    InputKind.percent => percentBps(raw),
    InputKind.code => narrow(raw),
    InputKind.day => calendarValue(raw, withTime: false),
    InputKind.timestamp => calendarValue(raw, withTime: true),
    InputKind.aliases => splitAliases(raw),
    InputKind.text => raw.trim(),
  };

  String? validate(String? text) {
    final raw = (text ?? '').trim();
    if (raw.isEmpty && !widget.optional && widget.kind != InputKind.aliases) {
      return context.tr('edit.required');
    }
    final value = parse(raw);
    if (widget.kind == InputKind.aliases) {
      if ((value as List<String>).length > 12 ||
          value.any((v) => v.characters.length > 30)) {
        return context.tr('edit.aliasLimit');
      }
    } else if (widget.kind == InputKind.code) {
      if (!RegExp(r'^\d+$').hasMatch(value) || value.length != widget.limit) {
        return context
            .tr('edit.digits')
            .replaceAll('{count}', '${widget.limit}');
      }
    } else if (value == null) {
      return context.tr(switch (widget.kind) {
        InputKind.percent => 'edit.rateLimit',
        InputKind.day => 'edit.dateFormat',
        InputKind.timestamp => 'edit.invalidTimestamp',
        _ => 'edit.invalidValue',
      });
    } else if (widget.kind == InputKind.text &&
        raw.characters.length > widget.limit) {
      return context.tr('edit.maxLength').replaceAll('{n}', '${widget.limit}');
    }
    return widget.check?.call();
  }

  void change(String text) {
    final value = parse(text);
    if (value != null) {
      if (value == widget.defaultName) {
        widget.map.remove(widget.property);
      } else {
        widget.map[widget.property] = value;
      }
    }
    widget.onEdited?.call();
  }

  Future<void> pick() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final time = widget.kind == InputKind.timestamp;
    final stored = widget.map[widget.property] as String;
    final wall =
        DateTime.tryParse(stored.split('+').first) ??
        DateTime.now().toUtc().add(const Duration(hours: 9));
    final date = await showDatePicker(
      context: context,
      locale: Localizations.localeOf(context),
      firstDate: DateTime(1),
      lastDate: DateTime(9999, 12, 31),
      initialDate: wall,
    );
    if (date == null || !mounted) return;
    String two(int n) => n.toString().padLeft(2, '0');
    var raw =
        '${date.year.toString().padLeft(4, "0")}/${two(date.month)}/${two(date.day)}';
    if (time) {
      final clock = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(wall),
        builder: (ctx, child) => MediaQuery(
          data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        ),
      );
      if (clock == null || !mounted) return;
      raw += ' ${two(clock.hour)}:${two(clock.minute)}:${two(wall.second)}';
    }
    controller.text = raw;
    change(raw);
  }

  @override
  Widget build(BuildContext context) {
    final date =
        widget.kind == InputKind.day || widget.kind == InputKind.timestamp;
    final numeric =
        widget.kind == InputKind.amount || widget.kind == InputKind.code;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: TextFormField(
        key: Key(widget.name),
        controller: controller,
        autocorrect: false,
        keyboardType: numeric
            ? TextInputType.number
            : widget.multiline
            ? TextInputType.multiline
            : TextInputType.text,
        textInputAction: widget.multiline
            ? TextInputAction.newline
            : TextInputAction.done,
        maxLines: widget.multiline ? 4 : 1,
        minLines: widget.multiline ? 2 : 1,
        decoration: InputDecoration(
          labelText: widget.caption,
          floatingLabelBehavior: FloatingLabelBehavior.always,
          labelStyle: jp(15, color: navy),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 14,
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xffc5cfdc)),
            borderRadius: BorderRadius.circular(10),
          ),
          errorMaxLines: 3,
          isDense: true,
          hintText: date
              ? widget.kind == InputKind.timestamp
                    ? 'YYYY/MM/DD HH:mm:ss'
                    : 'YYYY/MM/DD'
              : null,
          suffixText: widget.kind == InputKind.percent ? '%' : null,
          suffixIcon: date
              ? IconButton(
                  onPressed: pick,
                  tooltip: context.tr('edit.calendar'),
                  icon: const Icon(Icons.calendar_month_outlined, size: 22),
                )
              : null,
        ),
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: validate,
        onChanged: change,
      ),
    );
  }
}

Widget choice(
  String name,
  String label,
  String initial,
  Map<String, String> options,
  ValueChanged<String> onChanged, {
  Map<String, String>? selectedLabels,
}) => Padding(
  padding: const EdgeInsets.only(top: 16),
  child: DropdownButtonFormField<String>(
    key: ValueKey('$name-$initial'),
    isExpanded: true,
    initialValue: initial,
    selectedItemBuilder: selectedLabels == null
        ? null
        : (_) => [
            for (final key in options.keys)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  selectedLabels[key]!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
      isDense: true,
    ),
    items: [
      for (final e in options.entries)
        DropdownMenuItem(
          value: e.key,
          child: Text(e.value, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
    ],
    onChanged: (value) {
      if (value != null) onChanged(value);
    },
  ),
);

// Keep the directory code as the lookup key. A local display name only
// overrides the selected branch for this account.
List<Widget> branchFields({
  required Json person,
  required Json bank,
  required String prefix,
  required String Function(String) label,
  required void Function(VoidCallback) modify,
}) {
  final branches = (bank['branches'] as List).cast<Json>();
  final code = person['branchCode'];
  final current = branches.firstWhere((b) => b['code'] == code);
  return [
    choice(
      prefix == 'owner' ? 'owner-branch' : 'branch',
      label('branchCode'),
      code,
      {for (final b in branches) b['code']: "${b['name']}  (${b['code']})"},
      (v) {
        if (v == code) return;
        modify(() {
          person['branchCode'] = v;
          person.remove('branchName');
        });
      },
      selectedLabels: {for (final b in branches) b['code']: b['code']},
    ),
    EditInput(
      person,
      'branchName',
      label('branchName'),
      name: '$prefix-branchName',
      key: ValueKey((bank['id'], code, current['name'])),
      defaultName: current['name'],
    ),
  ];
}

Future<bool> confirmChange(
  BuildContext context,
  String prompt,
  String action,
) async {
  final dismiss = context.tr('edit.dismiss');
  return await showDialog<bool>(
        context: context,
        builder: (sheet) => AlertDialog(
          title: Text(prompt),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(sheet, false),
              child: Text(dismiss),
            ),
            TextButton(
              onPressed: () => Navigator.pop(sheet, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;
}
