import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/app_state.dart';
import '../core/format.dart';
import '../core/icons.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';
import 'common.dart';
import 'parts.dart';
import 'problems.dart';

String _vehicleName(L t, String type) => switch (type) {
      'auto' => t.vehicleAuto,
      'trolley' => t.vehicleTrolley,
      _ => t.vehiclePickup,
    };

/// Farmer's view of the job's vehicle (screen 6): "Book vehicle", waiting
/// for the driver, the driver coming (call / cancel), or "said no".
/// Shown only while vehicles are switched on.
class FarmerRideCard extends StatefulWidget {
  const FarmerRideCard({super.key, required this.jobId});
  final String jobId;

  @override
  State<FarmerRideCard> createState() => _FarmerRideCardState();
}

class _FarmerRideCardState extends State<FarmerRideCard> {
  JobRide? _ride;
  bool _loaded = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final st = context.read<AppState>();
    if (!st.settings.flag('feature_vehicles')) return;
    JobRide? ride;
    try {
      ride = await st.repo.jobRide(widget.jobId);
    } catch (_) {
      ride = null; // the card is extra: never block the screen
    }
    if (!mounted) return;
    setState(() {
      _ride = ride;
      _loaded = true;
    });
  }

  Future<void> _cancel(JobRide r) async {
    final t = L.of(context);
    setState(() => _busy = true);
    final ok = await guard(context, () async {
      await context.read<AppState>().repo.cancelRide(r.rideId);
      return true;
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok != true) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(topSnack(context, content: Text(t.rideCancelled, style: km(18, color: Colors.white))));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    if (!st.settings.flag('feature_vehicles') || !_loaded) return const SizedBox.shrink();
    final r = _ride;

    final book = BigButton(
      label: t.bookVehicleBtn,
      sub: t.bookVehicleBtnSub,
      icon: KmIcon.pickup,
      height: 64,
      fontSize: 21,
      color: KmColors.purple,
      onTap: () async {
        await context.push('/book-ride');
        if (mounted) _load();
      },
    );
    if (r == null || r.status == 'cancelled' || r.status == 'done') return book;
    if (r.status == 'declined') {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        NoteBox(icon: KmIcon.info, main: t.rideDeclined(r.driverName), bg: KmColors.orangeNote, fg: KmColors.orangeText),
        const SizedBox(height: 10),
        book,
      ]);
    }

    final place = r.pickupLabel.isNotEmpty ? r.pickupLabel : st.villageName(r.pickupVillageId);
    final vehicle = '${_vehicleName(t, r.vehicleType)} ${r.vehicleNumber}';
    return KmBox(
      radius: 22,
      color: KmColors.purpleLight,
      borderColor: KmColors.purple,
      borderWidth: 2,
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Ico(r.waiting ? KmIcon.clock : KmIcon.pickup, size: 26, color: KmColors.purpleDark),
          const SizedBox(width: 10),
          Expanded(
            child: Text(r.waiting ? t.rideWaiting(r.driverName) : t.rideConfirmed(r.driverName, vehicle),
                style: km(19, weight: w8, color: KmColors.purpleDark, height: 1.2)),
          ),
          if (r.fare != null) Text(t.money(r.fare!), style: km(20, weight: w8, color: KmColors.orangeText)),
        ]),
        const SizedBox(height: 6),
        Text(t.ridePickupAt(clock(t, r.pickupAt), place), style: km(16, weight: w6, color: KmColors.text)),
        const SizedBox(height: 10),
        if (r.confirmed) ...[
          BigButton(
            label: t.trackVehicle,
            icon: KmIcon.pin,
            height: 56,
            fontSize: 18,
            color: KmColors.purple,
            onTap: () => context.push('/ride-track?job=${widget.jobId}&farmer=1'),
          ),
          const SizedBox(height: 10),
        ],
        Row(children: [
          if ((r.driverPhone ?? '').isNotEmpty) ...[
            Expanded(
              child: BigButton(
                label: t.callDriver,
                icon: KmIcon.phone,
                height: 56,
                fontSize: 18,
                color: KmColors.card,
                textColor: KmColors.purpleDark,
                borderColor: KmColors.purple,
                onTap: () => callPhone(r.driverPhone!),
              ),
            ),
            const SizedBox(width: 10),
          ],
          if (r.status != 'started')
            Expanded(
              child: BigButton(
                label: t.rideCancel,
                height: 56,
                fontSize: 18,
                color: KmColors.card,
                textColor: KmColors.red,
                borderColor: KmColors.red,
                busy: _busy,
                onTap: () => _cancel(r),
              ),
            ),
        ]),
      ]),
    );
  }
}

/// Worker's purple strip: the vehicle's pickup time and place, once the
/// driver has accepted. Nothing otherwise.
class WorkerRideStrip extends StatefulWidget {
  const WorkerRideStrip({super.key, required this.jobId});
  final String jobId;

  @override
  State<WorkerRideStrip> createState() => _WorkerRideStripState();
}

class _WorkerRideStripState extends State<WorkerRideStrip> {
  JobRide? _ride;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(WorkerRideStrip old) {
    super.didUpdateWidget(old);
    if (old.jobId != widget.jobId) {
      _ride = null;
      _load();
    }
  }

  Future<void> _load() async {
    final st = context.read<AppState>();
    if (!st.settings.flag('feature_vehicles')) return;
    JobRide? ride;
    try {
      ride = await st.repo.jobRide(widget.jobId);
    } catch (_) {
      ride = null;
    }
    if (!mounted) return;
    setState(() => _ride = ride);
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    final r = _ride;
    if (r == null || !r.confirmed) return const SizedBox.shrink();
    final place = r.pickupLabel.isNotEmpty ? r.pickupLabel : st.villageName(r.pickupVillageId);
    // Tap: screen 12, where the vehicle is.
    return KmBox(
      minHeight: 60,
      radius: 16,
      color: KmColors.purple,
      button: true,
      semanticLabel: '${t.rideForWorkers(clock(t, r.pickupAt), place)}. ${t.trackVehicle}',
      onTap: () => context.push('/ride-track?job=${widget.jobId}'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(children: [
        const Ico(KmIcon.pickup, size: 26, color: Colors.white),
        const SizedBox(width: 10),
        Expanded(
          child: TwoLine(
            t.rideForWorkers(clock(t, r.pickupAt), place),
            '${_vehicleName(t, r.vehicleType)} ${r.vehicleNumber} · ${r.driverName}',
            style: km(17, weight: w8, color: Colors.white, height: 1.2),
            subStyle: km(14, color: KmColors.purpleLight),
          ),
        ),
        const Ico(KmIcon.chevronRight, size: 24, color: Colors.white),
      ]),
    );
  }
}
