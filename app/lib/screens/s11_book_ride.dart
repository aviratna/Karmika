import 'package:go_router/go_router.dart';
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
import '../widgets/village_picker.dart';

/// Screen 11 · Book a vehicle for the workers of the farmer's current job:
/// vehicle type, the village where workers wait → the farm, nearby online
/// drivers with minutes away and fare (at each driver's own rate), Book.
class BookRideScreen extends StatefulWidget {
  const BookRideScreen({super.key});

  @override
  State<BookRideScreen> createState() => _BookRideScreenState();
}

class _BookRideScreenState extends State<BookRideScreen> {
  PostedJob? _job;
  bool _loaded = false;
  String _type = 'pickup';
  String? _pickup; // village id
  bool _pickingVillage = false;
  List<RideDriver>? _drivers;
  RideDriver? _chosen;
  bool _busy = false;
  int _ask = 0;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final st = context.read<AppState>();
    final job = await guard(context, () => st.repo.myCurrentJob());
    if (!mounted) return;
    setState(() {
      _job = job;
      _loaded = true;
      _pickup = st.profile?.villageId ?? job?.village;
      // The smallest vehicle that seats everyone.
      final seats = (st.settings.values['vehicle_seats'] as Map).cast<String, num>();
      if (job != null) {
        _type = seats.entries
                .where((e) => e.value >= job.workersNeeded)
                .fold<MapEntry<String, num>?>(null, (b, e) => b == null || e.value < b.value ? e : b)
                ?.key ??
            'trolley';
      }
    });
    if (job != null) _loadDrivers();
  }

  Future<void> _loadDrivers() async {
    final job = _job;
    final pickup = _pickup;
    if (job == null || pickup == null) return;
    final ask = ++_ask;
    setState(() {
      _drivers = null;
      _chosen = null;
    });
    final list = await guard(context, () => context.read<AppState>().repo.rideDrivers(job.id, _type, pickup));
    if (!mounted || ask != _ask) return;
    setState(() {
      _drivers = list ?? const [];
      _chosen = _drivers!.isEmpty ? null : _drivers!.first;
    });
  }

  Future<void> _book() async {
    final t = L.of(context);
    final st = context.read<AppState>();
    final job = _job!;
    final driver = _chosen!;
    setState(() => _busy = true);
    final ok = await guard(context, () async {
      await st.repo.bookRide(job.id, driver, _type, _pickup!);
      return true;
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok != true) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(topSnack(context, content: Text(t.bookDone, style: km(18, color: Colors.white))));
    context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    final header = KmHeader(title: t.bookTitle, sub: t.bookTitleSub, speak: t.speakBook);
    if (!_loaded) {
      return const Scaffold(
        backgroundColor: KmColors.page,
        body: Center(child: CircularProgressIndicator(color: KmColors.purple)),
      );
    }
    final job = _job;
    if (job == null) {
      return KmScreen(header: header, children: [
        EmptyState(title: t.bookNoJob, sub: '', icon: KmIcon.pickup),
      ]);
    }
    final seats = (st.settings.values['vehicle_seats'] as Map).cast<String, num>();
    final drivers = _drivers;
    final chosen = _chosen;

    Widget typeTile(String type, String name, KmIcon icon) {
      final on = _type == type;
      return Expanded(
        child: KmBox(
          minHeight: 104,
          radius: 20,
          color: on ? KmColors.purple : KmColors.card,
          borderColor: on ? KmColors.purple : KmColors.border,
          button: true,
          selected: on,
          semanticLabel: name,
          onTap: () {
            if (_type == type) return;
            setState(() => _type = type);
            _loadDrivers();
          },
          padding: const EdgeInsets.all(8),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Ico(icon, size: 36, color: on ? Colors.white : KmColors.text),
            const SizedBox(height: 4),
            Text(name, style: km(19, weight: w8, color: on ? Colors.white : KmColors.text)),
            Text(t.seatsN(t.digits((seats[type] ?? 0).toInt())),
                style: km(13, weight: w6, color: on ? Colors.white : KmColors.textSecondary)),
          ]),
        ),
      );
    }

    final pickupName = _pickup == null ? t.bookPickupPick : st.villageName(_pickup);
    final tripKm = drivers != null && drivers.isNotEmpty ? drivers.first.tripKm : null;

    return KmScreen(
      header: header,
      gap: 12,
      children: [
        StepLabel(t.bookStepVehicle, t.bookStepVehicleSub),
        Row(children: [
          typeTile('auto', t.vehicleAuto, KmIcon.auto),
          const SizedBox(width: 10),
          typeTile('pickup', t.vehiclePickup, KmIcon.pickup),
          const SizedBox(width: 10),
          typeTile('trolley', t.vehicleTrolley, KmIcon.trolley),
        ]),
        StepLabel(t.bookStepRoute, t.bookStepRouteSub),
        KmBox(
          radius: 20,
          borderColor: KmColors.border,
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(color: KmColors.green, borderRadius: BorderRadius.circular(6)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TwoLine(pickupName, t.bookPickupNote,
                    style: km(19, weight: w8), subStyle: km(14, color: KmColors.textSecondary)),
              ),
              KmBox(
                height: 48,
                radius: 12,
                button: true,
                semanticLabel: t.bookChange,
                onTap: () => setState(() => _pickingVillage = !_pickingVillage),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Center(
                  widthFactor: 1,
                  child: Text(t.bookChange,
                      style: km(17, weight: w8, color: KmColors.green)
                          .copyWith(decoration: TextDecoration.underline)),
                ),
              ),
            ]),
            if (_pickingVillage) ...[
              const SizedBox(height: 10),
              VillagePicker(
                value: (id: _pickup, typed: null),
                onChanged: (v) {
                  if (v.id == null) return;
                  setState(() {
                    _pickup = v.id;
                    _pickingVillage = false;
                  });
                  _loadDrivers();
                },
              ),
            ],
            Padding(
              padding: const EdgeInsets.only(left: 10),
              child: Container(width: 2, height: 18, color: KmColors.border),
            ),
            Row(children: [
              const Ico(KmIcon.pinFilled, size: 22, color: KmColors.orangeText),
              const SizedBox(width: 12),
              Expanded(
                child: TwoLine(tripKm == null ? t.bookFarm : t.bookFarmKm(t.km(tripKm)), t.bookFarmNote,
                    style: km(19, weight: w8), subStyle: km(14, color: KmColors.textSecondary)),
              ),
            ]),
          ]),
        ),
        StepLabel(t.bookStepDrivers, t.bookStepDriversSub),
        if (drivers == null)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator(color: KmColors.purple)),
          )
        else if (drivers.isEmpty)
          NoteBox(icon: KmIcon.info, main: t.noDrivers, bg: KmColors.neutral, fg: KmColors.text)
        else
          for (final (i, d) in drivers.indexed) _driverRow(t, i, d, identical(d, chosen)),
      ],
      bottom: [
        BigButton(
          label: chosen == null ? t.bookVehicleBtn : t.bookButton(t.money(chosen.fare)),
          icon: KmIcon.check,
          busy: _busy,
          onTap: chosen == null || _pickup == null ? null : _book,
        ),
      ],
    );
  }

  Widget _driverRow(L t, int i, RideDriver d, bool on) {
    final rating = d.rating;
    final sub = rating == null || rating <= 0
        ? t.driverMinutesNew(t.digits(d.minutesAway))
        : t.driverMinutes(ratingText(t, rating), t.digits(d.minutesAway));
    return KmBox(
      minHeight: 76,
      radius: 20,
      borderColor: on ? KmColors.purple : KmColors.border,
      borderWidth: on ? 3 : 2,
      button: true,
      selected: on,
      semanticLabel: '${d.name}, $sub, ${t.money(d.fare)}',
      onTap: () => setState(() => _chosen = d),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(children: [
        Container(
          width: 48,
          height: 48,
          decoration: const BoxDecoration(color: KmColors.purpleLight, shape: BoxShape.circle),
          child: Center(child: Text(t.digits(i + 1), style: km(20, weight: w8, color: KmColors.purpleDark))),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TwoLine(d.name, sub, style: km(19, weight: w8), subStyle: km(15, color: KmColors.textSecondary)),
        ),
        Text(t.money(d.fare), style: km(24, weight: w8, color: KmColors.orangeText)),
      ]),
    );
  }
}
