import 'package:flutter/rendering.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tessera_core/tessera_core.dart';

import 'theme.dart';

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    this.title,
    this.note,
    this.trailing,
    this.footer,
    this.padding = const EdgeInsets.fromLTRB(20, 0, 20, 20),
    required this.child,
  });
  final String? title;
  final String? note;
  final Widget? trailing;
  final Widget? footer;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: C.sheet,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(6),
      side: const BorderSide(color: C.rule),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(header: true, child: Text(title!, style: T.title)),
                      if (note != null) Text(note!, style: T.small),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        Padding(padding: padding, child: child),
        if (footer != null) ...[const Divider(), footer!],
      ],
    ),
  );
}

const pageSize = 5;

/// Five equal rows per page. Short pages keep their height so panels that sit
/// side by side stay aligned while paging.
class PagedRows<E> extends StatefulWidget {
  const PagedRows({
    super.key,
    required this.items,
    required this.row,
    required this.empty,
    this.rowHeight = 64,
    this.header,
  });
  final List<E> items;
  final Widget Function(BuildContext, E) row;
  final String empty;
  final double rowHeight;
  final Widget? header;

  @override
  State<PagedRows<E>> createState() => _PagedRowsState<E>();
}

class _PagedRowsState<E> extends State<PagedRows<E>> {
  var _page = 0;

  @override
  Widget build(BuildContext context) {
    final n = widget.items.length;
    final pages = n == 0 ? 1 : (n / pageSize).ceil();
    final page = _page.clamp(0, pages - 1);
    final visible = widget.items.skip(page * pageSize).take(pageSize).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.header != null) ...[widget.header!, const Divider()],
        SizedBox(
          height: widget.rowHeight * pageSize,
          child: n == 0
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(widget.empty, style: T.small, textAlign: TextAlign.center),
                  ),
                )
              : Column(
                  children: [
                    for (final (i, e) in visible.indexed)
                      Container(
                        height: widget.rowHeight,
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: i == pageSize - 1 ? Colors.transparent : C.rule,
                            ),
                          ),
                        ),
                        child: widget.row(context, e),
                      ),
                  ],
                ),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 8, 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  n == 0
                      ? 'Kosong'
                      : '${page * pageSize + 1} sampai ${page * pageSize + visible.length} dari ${count(n)}',
                  style: T.small,
                ),
              ),
              IconButton(
                tooltip: 'Halaman sebelumnya',
                onPressed: page == 0 ? null : () => setState(() => _page = page - 1),
                icon: const Icon(LucideIcons.chevronLeft, size: 18),
              ),
              Text('${page + 1}/$pages', style: T.small.copyWith(color: C.text)),
              IconButton(
                tooltip: 'Halaman berikutnya',
                onPressed: page >= pages - 1 ? null : () => setState(() => _page = page + 1),
                icon: const Icon(LucideIcons.chevronRight, size: 18),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Whole-row button with hover and focus treatment.
class RowButton extends StatelessWidget {
  const RowButton({super.key, required this.onTap, required this.child, this.selected = false});
  final VoidCallback? onTap;
  final Widget child;
  final bool selected;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? C.lapisWash : Colors.transparent,
    child: InkWell(
      onTap: onTap,
      hoverColor: const Color(0xFFF6F7FA),
      focusColor: C.lapisWash,
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: child),
    ),
  );
}

class TwoLine extends StatelessWidget {
  const TwoLine(this.first, this.second, {super.key, this.end = false, this.color});
  final String first;
  final String second;
  final bool end;
  final Color? color;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
    children: [
      Text(
        first,
        style: T.strong.copyWith(color: color),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      Text(second, style: T.small, maxLines: 1, overflow: TextOverflow.ellipsis),
    ],
  );
}

/// Two columns when there is room, stacked otherwise.
class SplitView extends StatelessWidget {
  const SplitView({
    super.key,
    required this.main,
    required this.side,
    this.sideWidth = 400,
    this.breakpoint = 980,
  });
  final Widget main;
  final Widget side;
  final double sideWidth;
  final double breakpoint;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => box.maxWidth < breakpoint
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [main, const SizedBox(height: 20), side],
          )
        : _EqualHeight(
            sideWidth: (box.maxWidth * 0.34).clamp(sideWidth * 0.85, 540),
            children: [main, side],
          ),
  );
}

/// Lays two panels side by side and stretches the shorter one. IntrinsicHeight
/// would do this too, but the panels hold LayoutBuilders and a map.
class _EqualHeight extends MultiChildRenderObjectWidget {
  const _EqualHeight({required this.sideWidth, required super.children});
  final double sideWidth;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderEqualHeight(sideWidth);

  @override
  void updateRenderObject(BuildContext context, _RenderEqualHeight object) =>
      object.sideWidth = sideWidth;
}

class _EqualHeightData extends ContainerBoxParentData<RenderBox> {}

class _RenderEqualHeight extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _EqualHeightData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _EqualHeightData> {
  _RenderEqualHeight(this._sideWidth);

  static const _gap = 20.0;

  double _sideWidth;
  set sideWidth(double value) {
    if (value == _sideWidth) return;
    _sideWidth = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _EqualHeightData) child.parentData = _EqualHeightData();
  }

  @override
  void performLayout() {
    final main = firstChild!, side = lastChild!;
    final mainWidth = constraints.maxWidth - _gap - _sideWidth;
    void lay(RenderBox child, double width, double height) => child.layout(
      BoxConstraints(minWidth: width, maxWidth: width, minHeight: height),
      parentUsesSize: true,
    );
    lay(main, mainWidth, 0);
    lay(side, _sideWidth, main.size.height);
    if (side.size.height > main.size.height) lay(main, mainWidth, side.size.height);
    (side.parentData! as _EqualHeightData).offset = Offset(mainWidth + _gap, 0);
    size = constraints.constrain(Size(constraints.maxWidth, side.size.height));
  }

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

void toast(BuildContext context, String message) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      content: Text(message, style: T.body.copyWith(color: C.onInk)),
      duration: const Duration(seconds: 3),
    ),
  );
