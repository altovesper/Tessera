import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as ll;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tessera_core/tessera_core.dart';
import 'package:tessera_data/tessera_data.dart';

import '../labels.dart';
import '../scope.dart';
import '../theme.dart';
import '../widgets.dart';
import 'shell.dart';

/// Grey with a little blue, lifted towards white.
const _mapTone = <double>[
  0.17, 0.42, 0.06, 0, 84, //
  0.17, 0.42, 0.06, 0, 87, //
  0.17, 0.42, 0.06, 0, 93, //
  0, 0, 0, 1, 0,
];

ll.LatLng _to(LatLng p) => ll.LatLng(p.lat, p.lng);

class SitesBody extends StatefulWidget {
  const SitesBody({super.key});

  @override
  State<SitesBody> createState() => _SitesBodyState();
}

class _SitesBodyState extends State<SitesBody> {
  final _map = MapController();
  var _siteId = 'ckr';
  Geofence? _draft;

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  void _select(WorkSite s) {
    setState(() {
      _siteId = s.id;
      _draft = null;
    });
    _map.move(_to(s.center), 17);
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final ws = store.site(_siteId);
    final fence = _draft ?? ws.site.fence;
    final attempts = store.attempts().where((a) => a.siteId == ws.id).toList();
    final located = attempts.where((a) => a.input.location.accuracyM <= 50).toList();
    final outside = located.where((a) => !fence.contains(a.input.location.position)).length;
    final newlyOut = _draft == null
        ? 0
        : located.where((a) => a.accepted && !fence.contains(a.input.location.position)).length;
    return SplitView(
      sideWidth: 380,
      main: Panel(
        title: ws.name,
        note: '${attempts.length} percobaan sejak Senin lalu, $outside di luar area',
        padding: EdgeInsets.zero,
        child: SizedBox(
          height: 520,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(5)),
            child: FlutterMap(
              mapController: _map,
              options: MapOptions(
                initialCenter: _to(ws.center),
                initialZoom: 17,
                minZoom: 13,
                maxZoom: 19,
                backgroundColor: const Color(0xFFE3E7ED),
                interactionOptions: const InteractionOptions(
                  flags:
                      InteractiveFlag.drag |
                      InteractiveFlag.pinchZoom |
                      InteractiveFlag.doubleTapZoom,
                ),
              ),
              children: [
                // Drained of colour so the fence and the attempts stay in front.
                ColorFiltered(
                  colorFilter: const ColorFilter.matrix(_mapTone),
                  child: TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'id.web.scripta.tessera',
                    maxNativeZoom: 19,
                  ),
                ),
                switch (fence) {
                  CircleFence(:final center, :final radiusM) => CircleLayer(
                    circles: [
                      CircleMarker(
                        point: _to(center),
                        radius: radiusM,
                        useRadiusInMeter: true,
                        color: const Color(0x262449C4),
                        borderColor: C.lapis,
                        borderStrokeWidth: 2.5,
                      ),
                    ],
                  ),
                  PolygonFence(:final vertices) => PolygonLayer(
                    polygons: [
                      Polygon(
                        points: [for (final v in vertices) _to(v)],
                        color: const Color(0x262449C4),
                        borderColor: C.lapis,
                        borderStrokeWidth: 2.5,
                      ),
                    ],
                  ),
                },
                MarkerLayer(
                  markers: [
                    for (final a in located.reversed)
                      Marker(
                        point: _to(a.input.location.position),
                        width: a.accepted ? 11 : 17,
                        height: a.accepted ? 11 : 17,
                        child: Tooltip(
                          message:
                              '${store.employee(a.employeeCode).name}, ${shortDate(a.at)} ${hm(ws.localTime(a.at))}\n${a.verdict.headline}',
                          child: GestureDetector(
                            onTap: () => showReceipt(context, a),
                            child: MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: a.verdict.decision == Decision.accepted
                                      ? C.pass
                                      : a.verdict.decision == Decision.needsReview
                                      ? const Color(0xFFC98A1B)
                                      : C.fail,
                                  border: Border.all(color: Colors.white, width: 1.5),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                                child: a.accepted
                                    ? null
                                    : const Icon(LucideIcons.x, size: 11, color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                if (fence is PolygonFence)
                  _VertexLayer(
                    vertices: fence.vertices,
                    onMoved: (v) => setState(() => _draft = PolygonFence(v)),
                  ),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Container(
                    color: const Color(0xE6FFFFFF),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    child: Text(
                      '© Kontributor OpenStreetMap',
                      style: T.small.copyWith(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      side: Panel(
        title: 'Area absen',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final s in store.sites)
              RowButton(
                selected: s.id == _siteId,
                onTap: () => _select(s),
                child: SizedBox(
                  height: 58,
                  child: Row(
                    children: [
                      Expanded(child: TwoLine(s.name, '${s.city}, ${s.zone}')),
                      Text(switch (s.site.fence) {
                        CircleFence(:final radiusM) => meters(radiusM),
                        PolygonFence(:final vertices) => '${vertices.length} titik',
                      }, style: T.mono),
                    ],
                  ),
                ),
              ),
            const Divider(height: 28),
            if (fence case CircleFence(:final center, :final radiusM)) ...[
              Row(
                children: [
                  const Expanded(child: Text('Radius', style: T.strong)),
                  Text(meters(radiusM), style: T.mono.copyWith(fontSize: 15)),
                ],
              ),
              Slider(
                value: radiusM,
                min: 30,
                max: 250,
                divisions: 44,
                label: meters(radiusM),
                onChanged: (v) => setState(() => _draft = CircleFence(center, v)),
              ),
            ] else
              const Text('Geser kotak putih di peta untuk mengubah batas gudang.', style: T.body),
            const SizedBox(height: 10),
            SizedBox(
              height: 64,
              child: Text(
                _draft == null
                    ? 'Akurasi GPS yang lebih buruk dari 50 m ditolak di lokasi ini.'
                    : newlyOut == 0
                    ? 'Dengan batas ini, semua absen yang diterima minggu lalu tetap di dalam area.'
                    : 'Dengan batas ini, $newlyOut absen yang diterima minggu lalu akan ditolak.',
                style: T.body.copyWith(color: newlyOut > 0 ? C.fail : C.muted),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _draft == null ? null : () => setState(() => _draft = null),
                    child: const Text('Batalkan'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: _draft == null
                        ? null
                        : () {
                            store.saveFence(ws.id, _draft!, actor: consoleUser);
                            setState(() => _draft = null);
                            toast(context, 'Area ${ws.name} disimpan.');
                          },
                    child: const Text('Simpan area'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Draggable corners of a polygon fence.
class _VertexLayer extends StatelessWidget {
  const _VertexLayer({required this.vertices, required this.onMoved});
  final List<LatLng> vertices;
  final ValueChanged<List<LatLng>> onMoved;

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    return MobileLayerTransformer(
      child: Stack(
        children: [
          for (final (i, v) in vertices.indexed)
            Builder(
              builder: (context) {
                final p = camera.latLngToScreenOffset(_to(v));
                return Positioned(
                  left: p.dx - 20,
                  top: p.dy - 20,
                  child: Semantics(
                    label: 'Titik batas ${i + 1}',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onPanUpdate: (d) {
                        final moved = camera.screenOffsetToLatLng(
                          camera.latLngToScreenOffset(_to(vertices[i])) + d.delta,
                        );
                        onMoved([...vertices]..[i] = LatLng(moved.latitude, moved.longitude));
                      },
                      child: MouseRegion(
                        cursor: SystemMouseCursors.move,
                        child: SizedBox.square(
                          dimension: 40,
                          child: Center(
                            child: Container(
                              width: 17,
                              height: 17,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: C.lapis, width: 3),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ),
                      ),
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
