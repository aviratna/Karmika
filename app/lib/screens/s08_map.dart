import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/format.dart';
import '../core/icons.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common.dart';
import '../widgets/parts.dart';
import '../widgets/problems.dart';

/// Screen 8 · Map: open jobs (orange) and workers per village (green) near
/// the person's village. Vehicles come with Phase 2 step 4.
///
/// The Android app shows a Google map. The web version shows the same
/// pins as a list (Google charges for maps on websites), and so do the
/// widget tests ([liveMap] = false).
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  /// Draw a real Google map. Off on the web and in tests.
  static bool liveMap = !kIsWeb;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  int _tab = 0; // 0 work, 1 workers, 2 vehicles
  String? _type; // null: all kinds of work
  int? _km;
  bool _loading = true;
  bool _noVillage = false;
  ({double lat, double lng})? _center;
  List<MapJob> _jobs = const [];
  List<MapVillage> _villages = const [];
  List<MapVehicles> _vehicles = const [];
  String? _vtype; // vehicle filter: null = all
  Object? _picked; // a MapJob or a MapVillage
  GoogleMapController? _map;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _map?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final st = context.read<AppState>();
    final kms = (st.settings.values['map_radius_km'] as List).cast<num>().map((n) => n.toInt()).toList();
    _km ??= kms.length > 1 ? kms[1] : kms.first;
    setState(() {
      _loading = true;
      _picked = null;
    });
    final got = await guard(context, () async {
      final center = _center ?? await st.repo.mapCenter();
      if (center == null) return (center, const <MapJob>[], const <MapVillage>[], const <MapVehicles>[]);
      final jobs = _tab == 0 ? await st.repo.mapJobs(_km!, workTypeId: _type) : const <MapJob>[];
      final villages = _tab == 1 ? await st.repo.mapWorkers(_km!, workTypeId: _type) : const <MapVillage>[];
      final vehicles = _tab == 2 ? await st.repo.mapVehicles(_km!, type: _vtype) : const <MapVehicles>[];
      return (center, jobs, villages, vehicles);
    });
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (got == null) return;
      _center = got.$1;
      _noVillage = got.$1 == null;
      _jobs = got.$2;
      _villages = got.$3;
      _vehicles = got.$4;
    });
    _fitCamera();
  }

  static double _zoomFor(int km) => switch (km) { <= 2 => 13.5, <= 5 => 12.3, _ => 11.3 };

  void _fitCamera() {
    final c = _center;
    if (c == null || _map == null) return;
    _map!.animateCamera(CameraUpdate.newLatLngZoom(LatLng(c.lat, c.lng), _zoomFor(_km!)));
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    final s = st.settings;
    final kms = (s.values['map_radius_km'] as List).cast<num>().map((n) => n.toInt()).toList();
    final radius = _km ?? kms.first;
    final vehicles = s.flag('feature_vehicles');
    final types = st.workTypes.where((w) => w.category == 'daily' && w.id != 'other').toList()
      ..sort((a, b) => a.sort.compareTo(b.sort));

    Widget chip(String label, bool on, VoidCallback onTap, {double minWidth = 0}) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: minWidth),
            child: KmBox(
              height: 48,
              radius: 14,
              color: on ? KmColors.black : KmColors.card,
              borderColor: on ? KmColors.black : KmColors.border,
              onTap: onTap,
              button: true,
              selected: on,
              semanticLabel: label,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                  widthFactor: 1,
                  child: Text(label, style: km(17, weight: w8, color: on ? Colors.white : KmColors.text))),
            ),
          ),
        );

    final count = switch (_tab) {
      0 => _jobs.length,
      1 => _villages.fold<int>(0, (n, v) => n + v.workers),
      _ => _vehicles.fold<int>(0, (n, v) => n + v.vehicles),
    };
    final summary = switch (_tab) {
      0 => t.mapJobsIn(t.digits(count), t.digits(radius)),
      1 => t.mapWorkersIn(t.digits(count), t.digits(radius), count),
      _ => t.mapVehiclesIn(t.digits(count), t.digits(radius)),
    };

    return KmScreen(
      header: KmHeader(title: t.mapTitle, sub: t.mapTitleSub, speak: t.speakMap),
      gap: 12,
      children: [
        SegTabs(
          labels: [t.mapTabWork, t.mapTabWorkers, if (vehicles) t.mapTabVehicles],
          index: _tab,
          height: 52,
          onChanged: (i) {
            setState(() => _tab = i);
            _load();
          },
        ),
        ...[
          SizedBox(
            height: 48,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              // Vehicles: filter by vehicle type; work and workers: by work.
              if (_tab == 2) ...[
                chip(t.mapAll, _vtype == null, () {
                  setState(() => _vtype = null);
                  _load();
                }, minWidth: 72),
                for (final (id, name) in [('auto', t.vehicleAuto), ('pickup', t.vehiclePickup), ('trolley', t.vehicleTrolley)])
                  chip(name, _vtype == id, () {
                    setState(() => _vtype = id);
                    _load();
                  }),
              ] else ...[
                chip(t.mapAll, _type == null, () {
                  setState(() => _type = null);
                  _load();
                }, minWidth: 72),
                for (final w in types)
                  chip(w.shortName(st.lang), _type == w.id, () {
                    setState(() => _type = w.id);
                    _load();
                  }),
              ],
            ]),
          ),
          Row(children: [
            Text(t.mapDistance, style: km(16, weight: w6, color: KmColors.textSecondary)),
            const SizedBox(width: 8),
            for (final k in kms)
              Expanded(
                child: chip(t.mapKm(t.digits(k)), k == radius, () {
                  setState(() => _km = k);
                  _load();
                }),
              ),
          ]),
          if (_noVillage)
            NoteBox(icon: KmIcon.pin, main: t.mapNoVillage, bg: KmColors.orangeNote, fg: KmColors.orangeText)
          else
            _area(t, st, summary),
          if (_picked != null) _card(t, st),
        ],
      ],
    );
  }

  /// The map (Android) or the same pins as a list (web, tests).
  Widget _area(L t, AppState st, String summary) {
    final c = _center;
    final badge = Positioned(
      left: 10,
      bottom: 10,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: KmColors.card, borderRadius: BorderRadius.circular(12)),
        child: Text(summary, style: km(15, weight: w8)),
      ),
    );
    if (MapScreen.liveMap && c != null) {
      final here = LatLng(c.lat, c.lng);
      return Container(
        height: 340,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: KmColors.border, width: 2),
        ),
        child: Stack(children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(target: here, zoom: _zoomFor(_km!)),
            onMapCreated: (m) {
              _map = m;
              _fitCamera();
            },
            myLocationEnabled: false, // no live location (privacy)
            myLocationButtonEnabled: false,
            mapToolbarEnabled: false,
            zoomControlsEnabled: false,
            circles: {
              Circle(
                circleId: const CircleId('radius'),
                center: here,
                radius: _km! * 1000.0,
                strokeWidth: 2,
                strokeColor: KmColors.blue,
                fillColor: KmColors.blue.withValues(alpha: 0.06),
              ),
            },
            markers: {
              Marker(
                markerId: const MarkerId('home'),
                position: here,
                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
                infoWindow: InfoWindow(title: t.mapYourVillage),
              ),
              for (final j in _jobs)
                Marker(
                  markerId: MarkerId('job-${j.jobId}'),
                  position: LatLng(j.lat, j.lng),
                  icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
                  onTap: () => setState(() => _picked = j),
                ),
              for (final v in _villages)
                Marker(
                  markerId: MarkerId('village-${v.villageId}'),
                  position: LatLng(v.lat, v.lng),
                  icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
                  onTap: () => setState(() => _picked = v),
                ),
              for (final v in _vehicles)
                Marker(
                  markerId: MarkerId('vehicles-${v.villageId}-${v.type}'),
                  // Types in one village side by side, not on top of each other.
                  position: LatLng(v.lat, v.lng + switch (v.type) { 'auto' => -0.002, 'trolley' => 0.002, _ => 0.0 }),
                  icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet),
                  onTap: () => setState(() => _picked = v),
                ),
            },
          ),
          if (_loading) const Center(child: CircularProgressIndicator(color: KmColors.orange)),
          badge,
        ]),
      );
    }
    // List instead of a map.
    if (_loading) {
      return const Padding(
          padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator(color: KmColors.orange)));
    }
    final rows = <Widget>[
      Text(summary, style: km(17, weight: w8)),
      if (_jobs.isEmpty && _villages.isEmpty && _vehicles.isEmpty)
        Text(t.mapNothing, style: km(16, color: KmColors.textSecondary)),
      for (final j in _jobs)
        _ListRow(
          color: KmColors.orange,
          icon: KmIcon.briefcase,
          main: '${st.workName(j.workTypeId, j.workTitle)} · ${t.money(j.rate)}',
          sub: t.kmShort(t.km(j.distanceKm)),
          picked: identical(_picked, j),
          onTap: () => setState(() => _picked = j),
        ),
      for (final v in _villages)
        _ListRow(
          color: KmColors.green,
          icon: KmIcon.users,
          main: t.mapWorkersHere(t.digits(v.workers), st.villageName(v.villageId), v.workers),
          sub: t.kmShort(t.km(v.distanceKm)),
          picked: identical(_picked, v),
          onTap: () => setState(() => _picked = v),
        ),
      for (final v in _vehicles)
        _ListRow(
          color: KmColors.purple,
          icon: _vehicleIcon(v.type),
          main: t.mapVehiclesHere(t.digits(v.vehicles), _vehicleName(t, v.type), st.villageName(v.villageId)),
          sub: t.kmShort(t.km(v.distanceKm)),
          picked: identical(_picked, v),
          onTap: () => setState(() => _picked = v),
        ),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (final r in rows) Padding(padding: const EdgeInsets.only(bottom: 8), child: r),
    ]);
  }

  /// The card for the tapped pin, with its action.
  Widget _card(L t, AppState st) {
    final p = _picked;
    final (String main, String sub, String action, VoidCallback onTap, Color color) = switch (p) {
      MapJob j => (
          '${st.workName(j.workTypeId, j.workTitle)} · ${t.money(j.rate)}',
          '${t.kmShort(t.km(j.distanceKm))} · ${t.when(j.startsAt, j.startsAt.hour, j.startsAt.minute)}',
          t.mapView,
          () => context.push('/alert?job=${j.jobId}'),
          KmColors.orange,
        ),
      MapVillage v => (
          t.mapWorkersHere(t.digits(v.workers), st.villageName(v.villageId), v.workers),
          t.kmShort(t.km(v.distanceKm)),
          t.mapCallWorkers,
          () {
            st.repo.focusJobId = null;
            context.push('/post');
          },
          KmColors.green,
        ),
      MapVehicles v => (
          t.mapVehiclesHere(t.digits(v.vehicles), _vehicleName(t, v.type), st.villageName(v.villageId)),
          t.kmShort(t.km(v.distanceKm)),
          t.mapBook,
          () => context.push('/book-ride'),
          KmColors.purple,
        ),
      _ => ('', '', '', () {}, KmColors.green),
    };
    return KmBox(
      borderColor: KmColors.border,
      radius: 20,
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: const Center(child: Ico(KmIcon.pin, size: 26, color: Colors.white)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TwoLine(main, sub, style: km(19, weight: w8, height: 1.2), subStyle: km(15, color: KmColors.textSecondary)),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 96,
          child: KmBox(
            height: 60,
            radius: 16,
            color: KmColors.green,
            button: true,
            onTap: onTap,
            semanticLabel: action,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(action, style: km(19, weight: w8, color: Colors.white)),
                ),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class _ListRow extends StatelessWidget {
  const _ListRow({
    required this.color,
    required this.icon,
    required this.main,
    required this.sub,
    required this.picked,
    required this.onTap,
  });
  final Color color;
  final KmIcon icon;
  final String main;
  final String sub;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => KmBox(
        minHeight: 64,
        radius: 16,
        borderColor: picked ? color : KmColors.border,
        borderWidth: picked ? 3 : 2,
        onTap: onTap,
        button: true,
        selected: picked,
        semanticLabel: '$main, $sub',
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(children: [
          Ico(icon, size: 26, color: color),
          const SizedBox(width: 12),
          Expanded(child: TwoLine(main, sub, style: km(18, weight: w8), subStyle: km(14, color: KmColors.textSecondary))),
        ]),
      );
}

String _vehicleName(L t, String type) => switch (type) {
      'auto' => t.vehicleAuto,
      'trolley' => t.vehicleTrolley,
      _ => t.vehiclePickup,
    };

KmIcon _vehicleIcon(String type) => switch (type) {
      'auto' => KmIcon.auto,
      'trolley' => KmIcon.trolley,
      _ => KmIcon.pickup,
    };
