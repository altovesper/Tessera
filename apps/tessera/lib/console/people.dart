import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../labels.dart';
import '../scope.dart';
import '../theme.dart';
import '../tiles.dart';
import '../widgets.dart';
import 'shell.dart';

class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.focus, required this.onChanged});
  final FocusNode focus;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => TextField(
    focusNode: focus,
    style: T.body,
    onChanged: onChanged,
    decoration: const InputDecoration(
      hintText: 'Cari nama atau kode pegawai',
      prefixIcon: Icon(LucideIcons.search, size: 18, color: C.muted),
      suffixText: '/',
      suffixStyle: T.mono,
    ),
  );
}

class PeopleBody extends StatefulWidget {
  const PeopleBody({super.key});

  @override
  State<PeopleBody> createState() => _PeopleBodyState();
}

class _PeopleBodyState extends State<PeopleBody> {
  final _focus = FocusNode();
  var _query = '';
  String? _site;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  bool _onKey(KeyEvent e) {
    final typing = FocusManager.instance.primaryFocus?.context?.widget is EditableText;
    if (e is! KeyDownEvent || e.character != '/' || typing) return false;
    _focus.requestFocus();
    return true;
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final q = _query.trim().toLowerCase();
    final rows = store.employees
        .where(
          (e) =>
              (_site == null || e.siteId == _site) &&
              ('${e.name} ${e.code}'.toLowerCase().contains(q)),
        )
        .toList();
    final attempts = store.todayAttempts;
    return Panel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: 320,
                  child: SearchField(focus: _focus, onChanged: (v) => setState(() => _query = v)),
                ),
                SizedBox(
                  width: 220,
                  child: DropdownButtonFormField<String?>(
                    initialValue: _site,
                    isExpanded: true,
                    dropdownColor: C.sheet,
                    style: T.body,
                    icon: const Icon(LucideIcons.chevronDown, size: 18),
                    decoration: const InputDecoration(),
                    items: [
                      const DropdownMenuItem(child: Text('Semua lokasi')),
                      for (final s in store.sites)
                        DropdownMenuItem(
                          value: s.id,
                          child: Text(s.name, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (v) => setState(() => _site = v),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          PagedRows(
            key: ValueKey((q, _site)),
            items: rows,
            rowHeight: 68,
            empty: 'Tidak ada pegawai yang cocok. Coba sebagian nama saja.',
            row: (context, e) {
              final state = store.stateOf(e, attempts);
              final last = store.attempts(employeeCode: e.code).firstOrNull;
              return RowButton(
                onTap: last == null ? null : () => showReceipt(context, last),
                child: LayoutBuilder(
                  builder: (context, box) => Row(
                    children: [
                      Expanded(flex: 3, child: TwoLine(e.name, e.code)),
                      if (box.maxWidth > 700)
                        Expanded(
                          flex: 3,
                          child: TwoLine(
                            e.division,
                            '${store.site(e.siteId).shortName}, ${e.shift.name.toLowerCase()} ${minuteOfDay(e.shift.startMinute)}',
                          ),
                        ),
                      if (box.maxWidth > 560) ...[
                        DayStrip(store.history(e.code)),
                        const SizedBox(width: 20),
                      ],
                      SizedBox(
                        width: 116,
                        child: Text(
                          state.label,
                          textAlign: TextAlign.right,
                          style: T.strong.copyWith(color: state.color),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
