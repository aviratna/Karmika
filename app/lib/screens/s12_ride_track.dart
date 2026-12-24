import 'dart:async';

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
import 's08_map.dart';

/// Screen 12 · Track the vehicle: where it is (only while the driver's
/// trip runs), minutes to the pickup, the driver card with call, the
/// pickup time and place, and "I'm at pickup" for workers.
class RideTrackScreen extends StatefulWidget {
  const RideTrackScreen({super.key, required this.jobId, this.worker = true});
  final String jobId;

  /// A worker on the job (shows "I'm at pickup"); false for the farmer.
  final bool worker;

  @override
  State<RideTrackScreen> createState() => _RideTrackScreenState();
}

class _RideTrackScreenState extends State<RideTrackScreen> {
  RideTrack? _track;
  bool _loaded = false;
  bool _busy = false;
  Timer? _again;
  GoogleMapController? _map;

  @override
  void initState() {
    super.initState();
    _load();
    // Fresh position while the screen is open; nothing in the background.
    _again = Timer.periodic(const Duration(seconds: 15), (_) => _load(quiet: true));
  }

  @override
  void dispose() {
    _again?.cancel();
    _map?.dispose();
    super.dispose();
  }

  Future<void> _load({bool quiet = false}) async {
    final repo = context.read<AppState>().repo;
    RideTrack? track;
    if (quiet) {
      try {
        track = await repo.rideTrack(widget.jobId);
      } catch (_) {
        return; // keep the last picture on a weak network
      }
    } else {
      track = await guard<RideTrack?>(context, () => repo.rideTrack(widget.jobId));
    }
    if (!mounted) return;
    setState(() {
      _track = track;
      _loaded = true;
    });
  }

  Future<void> _atPickup(RideTrack r) async {
    final t = L.of(context);
    setState(() => _busy = true);
    final ok = await guard(context, () async {
      await context.read<AppState>().repo.atPickup(r.rideId);
      return true;
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok != true) return;
    setState(() => r.iAmWaiting = true);
    ScaffoldMessenger.of(context)
        .showSnackBar(topSnack(context, content: Text(t.atPickupSaved, style: km(18, color: Colors.white))));
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    final header = KmHeader(title: t.trackTitle, sub: t.trackTitleSub, speak: t.speakTrack);
    if (!_loaded) {
      return const Scaffold(
        backgroundColor: KmColors.page,
        body: Center(child: CircularProgressIndicator(color: KmColors.purple)),
      );
    }
    final r = _track;
    if (r == null) {
      return KmScreen(header: header, children: [EmptyState(title: t.trackNone, sub: '', icon: KmIcon.pickup)]);
    }
    final place = r.pickupLabel.isNotEmpty ? r.pickupLabel : st.villageName(r.pickupVillageId);
    final vehicleName = switch (r.vehicleType) {
      'auto' => t.vehicleAuto,
      'trolley' => t.vehicleTrolley,
      _ => t.vehiclePickup,
    };

    // The black chip: minutes to the pickup (or to the farm once picked up).
    final (String chipMain, String chipSub) = r.minutes == null
        ? (t.trackNotYet, '')
        : r.pickedUp
            ? (t.trackToFarm(t.digits(r.minutes!)), '')
            : (t.trackMinutes(t.digits(r.minutes!)), t.trackMinutesSub(t.digits(r.minutes!), t.km(r.distanceKm ?? 0)));
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(color: KmColors.black, borderRadius: BorderRadius.circular(16)),
      child: Semantics(
        liveRegion: true,
        child: TwoLine(chipMain, chipSub,
            style: km(r.minutes == null ? 18 : 26, weight: w8, color: Colors.white, height: 1.1),
            subStyle: km(13, color: Colors.white70)),
      ),
    );

    return KmScreen(
      header: header,
      gap: 12,
      children: [
        if (MapScreen.liveMap) _mapBox(t, r, chip) else chip,
        KmBox(
          radius: 22,
          borderColor: KmColors.border,
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(color: KmColors.purpleLight, shape: BoxShape.circle),
              child: const Center(child: Ico(KmIcon.steering, size: 28, color: KmColors.purpleDark)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                    r.driverRating == null || r.driverRating! <= 0
                        ? r.driverName
                        : '${r.driverName} · ★ ${ratingText(t, r.driverRating!)}',
                    style: km(19, weight: w8)),
                Text('$vehicleName · ${r.vehicleNumber}', style: km(15, color: KmColors.textSecondary)),
                Text(t.trackSeats(t.digits(r.seats), t.digits(r.vehicleSeats)),
                    style: km(15, color: KmColors.textSecondary)),
              ]),
            ),
            if (r.driverPhone.isNotEmpty)
              SizedBox(
                width: 64,
                child: KmBox(
                  height: 64,
                  radius: 18,
                  color: KmColors.green,
                  button: true,
                  semanticLabel: t.callDriver,
                  onTap: () => callPhone(r.driverPhone),
                  child: const Center(child: Ico(KmIcon.phone, size: 28, color: Colors.white)),
                ),
              ),
          ]),
        ),
        NoteBox(
          icon: KmIcon.clock,
          main: t.trackPickupNote(clock(t, r.pickupAt), place),
          sub: t.trackPickupNoteSub,
          bg: KmColors.orangeNote,
          fg: KmColors.orangeText,
        ),
        if (widget.worker && r.iAmWaiting)
          NoteBox(icon: KmIcon.checkCircle, main: t.atPickupDone, bg: KmColors.greenLight, fg: KmColors.greenText),
      ],
      bottom: [
        if (widget.worker && !r.iAmWaiting && !r.pickedUp)
          BigButton(
            label: t.atPickup,
            sub: t.atPickupSub,
            icon: KmIcon.pin,
            busy: _busy,
            onTap: () => _atPickup(r),
          ),
      ],
    );
  }

  Widget _mapBox(L t, RideTrack r, Widget chip) {
    final pickup = LatLng(r.pickupLat, r.pickupLng);
    final farm = LatLng(r.farmLat, r.farmLng);
    final car = r.vehicleLat == null ? null : LatLng(r.vehicleLat!, r.vehicleLng!);
    final points = [?car, pickup, farm];
    final bounds = LatLngBounds(
      southwest: LatLng(points.map((p) => p.latitude).reduce((a, b) => a < b ? a : b),
          points.map((p) => p.longitude).reduce((a, b) => a < b ? a : b)),
      northeast: LatLng(points.map((p) => p.latitude).reduce((a, b) => a > b ? a : b),
          points.map((p) => p.longitude).reduce((a, b) => a > b ? a : b)),
    );
    return Container(
      height: 330,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: KmColors.border, width: 2),
      ),
      child: Stack(children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(target: pickup, zoom: 13),
          onMapCreated: (m) {
            _map = m;
            Future.delayed(const Duration(milliseconds: 300),
                () => _map?.animateCamera(CameraUpdate.newLatLngBounds(bounds, 48)));
          },
          myLocationEnabled: false,
          myLocationButtonEnabled: false,
          mapToolbarEnabled: false,
          zoomControlsEnabled: false,
          polylines: {
            Polyline(
              polylineId: const PolylineId('route'),
              points: points,
              color: KmColors.purple,
              width: 5,
              patterns: [PatternItem.dot, PatternItem.gap(10)],
            ),
          },
          markers: {
            if (car != null)
              Marker(
                markerId: const MarkerId('vehicle'),
                position: car,
                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet),
                infoWindow: InfoWindow(title: r.vehicleNumber),
              ),
            Marker(
              markerId: const MarkerId('pickup'),
              position: pickup,
              icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
              infoWindow: InfoWindow(title: widget.worker ? t.trackYouHere : t.trackPickupHere),
            ),
            Marker(
              markerId: const MarkerId('farm'),
              position: farm,
              icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
              infoWindow: InfoWindow(title: t.trackFarm),
            ),
          },
        ),
        Positioned(left: 12, top: 12, child: chip),
      ]),
    );
  }
}
