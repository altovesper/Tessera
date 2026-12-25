import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../platform/front_page.dart';
import '../theme.dart';

/// The console accounts of the sample company.
const _accounts = [
  ('Maya Kusumawardani', 'HR, semua lokasi'),
  ('Hendra Wibisono', 'Supervisor, Gudang Cikarang'),
  ('Sari Puspita', 'Direksi, hanya melihat'),
];

/// Who is signed in, at the foot of the console navigation. Signing out and
/// switching are laid out as they will work, and switched off in the demo.
class AccountBlock extends StatelessWidget {
  const AccountBlock({super.key, required this.compact});
  final bool compact;

  @override
  Widget build(BuildContext context) => MenuAnchor(
    alignmentOffset: const Offset(10, 6),
    style: const MenuStyle(
      backgroundColor: WidgetStatePropertyAll(C.sheet),
      surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(vertical: 8)),
      side: WidgetStatePropertyAll(BorderSide(color: C.rule)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(6))),
      ),
    ),
    menuChildren: [
      for (final (i, (name, role)) in _accounts.indexed)
        MenuItemButton(
          onPressed: null,
          child: SizedBox(
            width: 256,
            height: 54,
            child: _Person(name: name, role: role, trailing: i == 0, muted: i > 0),
          ),
        ),
      const Divider(height: 13),
      const MenuItemButton(
        onPressed: null,
        leadingIcon: Icon(LucideIcons.logOut, size: 18, color: C.muted),
        child: Text('Keluar', style: TextStyle(color: C.muted)),
      ),
      if (hasFrontPage)
        const MenuItemButton(
          onPressed: openFrontPage,
          leadingIcon: Icon(LucideIcons.house, size: 18, color: C.text),
          child: Text('Ke halaman depan', style: T.body),
        ),
      const Padding(
        padding: EdgeInsets.fromLTRB(12, 8, 12, 6),
        child: SizedBox(
          width: 256,
          child: Text('Ganti akun dan keluar dimatikan di demo ini.', style: T.small),
        ),
      ),
    ],
    builder: (context, menu, _) {
      final (name, role) = _accounts.first;
      return Semantics(
        button: true,
        label: 'Akun $name, $role',
        excludeSemantics: true,
        onTap: () => menu.isOpen ? menu.close() : menu.open(),
        expanded: menu.isOpen,
        child: InkWell(
          onTap: () => menu.isOpen ? menu.close() : menu.open(),
          child: Container(
            height: compact ? 82 : 72,
            padding: EdgeInsets.symmetric(horizontal: compact ? 0 : 16),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: C.rule)),
            ),
            child: compact
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _Initials(name),
                      const SizedBox(height: 5),
                      Text(
                        name.split(' ').first,
                        style: T.small.copyWith(fontSize: 12.5, height: 1.2, color: C.text),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        child: _Person(name: name, role: role),
                      ),
                      const Icon(LucideIcons.chevronsUpDown, size: 17, color: C.muted),
                    ],
                  ),
          ),
        ),
      );
    },
  );
}

class _Person extends StatelessWidget {
  const _Person({
    required this.name,
    required this.role,
    this.trailing = false,
    this.muted = false,
  });
  final String name;
  final String role;
  final bool trailing;
  final bool muted;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _Initials(name, muted: muted),
      const SizedBox(width: 11),
      Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: T.strong.copyWith(fontSize: 14, height: 1.3, color: muted ? C.muted : C.text),
            ),
            Text(
              role,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: T.small.copyWith(fontSize: 12.5, height: 1.3),
            ),
          ],
        ),
      ),
      if (trailing) const Icon(LucideIcons.check, size: 17, color: C.lapis),
    ],
  );
}

class _Initials extends StatelessWidget {
  const _Initials(this.name, {this.muted = false});
  final String name;
  final bool muted;

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: muted ? C.porcelain : C.ink,
      borderRadius: BorderRadius.circular(3),
    ),
    child: Text(
      name.split(' ').take(2).map((w) => w[0]).join(),
      style: T.strong.copyWith(fontSize: 13, color: muted ? C.muted : C.lapisLight),
    ),
  );
}
