import 'package:material_ui/material_ui.dart';

import '../labels.dart';
import '../scope.dart';
import '../theme.dart';
import '../widgets.dart';

class AuditBody extends StatelessWidget {
  const AuditBody({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    return Panel(
      padding: EdgeInsets.zero,
      child: PagedRows(
        items: store.audit,
        rowHeight: 70,
        empty: 'Belum ada perubahan yang tercatat.',
        row: (context, a) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              SizedBox(width: 128, child: TwoLine(shortDate(a.at), hm(a.at))),
              Expanded(child: TwoLine(a.action, a.detail)),
              const SizedBox(width: 12),
              SizedBox(
                width: 150,
                child: Text(
                  a.actor,
                  textAlign: TextAlign.right,
                  style: T.small,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
