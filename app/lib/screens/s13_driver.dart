import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_state.dart';
import '../core/format.dart';
import '../core/icons.dart';
import '../core/theme.dart';
import '../data/models.dart';
import '../l10n/app_localizations.dart';
import '../widgets/common.dart';
import '../widgets/parts.dart';
import '../widgets/problems.dart';

/// Screen 13 · Driver: online / offline, new bookings (Accept / No), the
/// current trip's stops to tick, and today's earnings. A driver without a
/// vehicle first sees the vehicle form ([VehicleForm]).
class DriverScreen extends StatefulWidget {
  const DriverScreen({super.key});

  @override
  State<DriverScreen> createState() => _DriverScreenState();
}

class _DriverScreenState extends State<DriverScreen> {
  DriverHome? _home;
  bool _editVehicle = false;
  bool _busy = false;

  /// Sends the position during a trip, only while this screen is open.
  Timer? _share;
  String? _sharingRide;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _share?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final home = await guard(context, () => context.read<AppState>().repo.driverHome());
    if (!mounted || home == null) return;
    setState(() => _home = home);
    _shareFor(home.trip);
  }

  /// Starts or stops sharing the position for [trip] (screen 12 for workers).
  void _shareFor(Trip? trip) {
    final ride = trip?.rideId;
    if (ride == _sharingRide) return;
    _share?.cancel();
    _share = null;
    _sharingRide = ride;
    if (ride == null) return;
    final st = context.read<AppState>();
    final every = Duration(seconds: st.settings.integer('ride_position_every_s'));
    Future<void> send() async {
      final p = await st.locator.read();
      if (p == null || _sharingRide != ride) return;
      try {
        await st.repo.ridePosition(ride, p.lat, p.lng, p.accuracyM);
      } catch (_) {
        // weak network: the next one goes in a few seconds
      }
    }

    send();
    _share = Timer.periodic(every, (_) => send());
  }

  /// Runs a change, then reloads the screen.
  Future<void> _do(Future<void> Function() fn, {String? done}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await guard(context, () async {
      await fn();
      return true;
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok != true) return;
    if (done != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(topSnack(context, content: Text(done, style: km(18, color: Colors.white))));
    }
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final home = _home;
    if (home == null) {
      return const Scaffold(
        backgroundColor: KmColors.page,
        body: Center(child: CircularProgressIndicator(color: KmColors.purple)),
      );
    }
    if (home.vehicle == null || _editVehicle) {
      return VehicleForm(
        start: home.vehicle,
        onSaved: () {
          setState(() => _editVehicle = false);
          _load();
        },
      );
    }
    return _driverHome(home);
  }

  Widget _driverHome(DriverHome home) {
    final t = L.of(context);
    final st = context.read<AppState>();
    final repo = st.repo;
    final trip = home.trip;

    final toggle = Semantics(
      toggled: home.online,
      button: true,
      label: home.online ? t.driverOnline : t.driverOffline,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => _do(() => repo.setDriverOnline(!home.online)),
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: home.online ? KmColors.greenLight : KmColors.neutral,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: home.online ? KmColors.green : KmColors.border, width: 2),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                  color: home.online ? KmColors.green : KmColors.textSecondary, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Text(home.online ? t.driverOnline : t.driverOffline,
                style: km(18, weight: w8, color: home.online ? KmColors.green : KmColors.text)),
          ]),
        ),
      ),
    );

    TripStop? next;
    if (trip != null) {
      for (final s in trip.stops) {
        if (!s.ticked) {
          next = s;
          break;
        }
      }
    }

    return KmScreen(
      gap: 14,
      header: KmHeader(
        title: t.driverTitle,
        sub: t.driverTitleSub,
        speak: t.speakDriver,
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          toggle,
          const SizedBox(width: 8),
          SpeakerButton(text: t.speakDriver, size: 52),
        ]),
      ),
      children: [
        if (!home.online)
          NoteBox(
              icon: KmIcon.info,
              main: t.driverOfflineNote,
              sub: t.driverOfflineNoteSub,
              bg: KmColors.neutral,
              fg: KmColors.text),
        for (final o in home.offers) _offerCard(t, st, o),
        if (trip != null) ..._tripPart(t, st, trip) else if (home.offers.isEmpty)
          Text(t.noTrip, textAlign: TextAlign.center, style: km(18, weight: w6, color: KmColors.textSecondary)),
        Row(children: [
          Expanded(
            child: _tile(t.todayEarned, t.money(home.earnedToday), KmColors.orangeNote, KmColors.orangeText),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _tile(t.todayTrips, t.digits(home.tripsToday), KmColors.purpleLight, KmColors.purpleDark),
          ),
        ]),
        KmBox(
          minHeight: 56,
          radius: 18,
          borderColor: KmColors.border,
          button: true,
          semanticLabel: t.changeVehicle,
          onTap: () => setState(() => _editVehicle = true),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Center(
            child: TwoLine(
              '${t.changeVehicle} · ${home.vehicle!.number}',
              t.changeVehicleSub,
              align: CrossAxisAlignment.center,
              style: km(18, weight: w8),
              subStyle: km(14, color: KmColors.textSecondary),
            ),
          ),
        ),
      ],
      bottom: [
        if (trip != null)
          Row(children: [
            Expanded(
              child: BigButton(
                label: t.showRoad,
                sub: t.showRoadSub,
                icon: KmIcon.navigate,
                height: 72,
                fontSize: 21,
                color: KmColors.purple,
                onTap: next == null ? null : () => _navigate(next!),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 80,
              child: KmBox(
                height: 72,
                radius: 22,
                color: KmColors.black,
                button: true,
                semanticLabel: t.callBooker,
                onTap: trip.bookerPhone.isEmpty ? null : () => callPhone(trip.bookerPhone),
                child: const Center(child: Ico(KmIcon.phone, size: 30, color: Colors.white)),
              ),
            ),
          ]),
      ],
    );
  }

  /// Opens Google Maps (or any maps app) with the road to the next stop.
  Future<void> _navigate(TripStop s) => launchUrl(
      Uri.parse('https://www.google.com/maps/dir/?api=1&destination=${s.lat},${s.lng}&travelmode=driving'),
      mode: LaunchMode.externalApplication);

  Widget _offerCard(L t, AppState st, RideOffer o) {
    final from = o.fromLabel.isNotEmpty ? o.fromLabel : st.villageName(o.fromVillageId);
    final when = t.when(o.pickupAt, o.pickupAt.hour, o.pickupAt.minute);
    final details = o.fromMeKm == null
        ? t.bookingDetailsShort(when, t.km(o.distanceKm))
        : t.bookingDetails(when, t.km(o.distanceKm), t.km(o.fromMeKm!));
    return KmBox(
      radius: 24,
      borderColor: KmColors.purple,
      borderWidth: 3,
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Ico(KmIcon.bell, size: 20, color: KmColors.purpleDark),
          const SizedBox(width: 6),
          Expanded(
            child: Text('${t.newBooking}${t.newBookingSub.isEmpty ? '' : ' · ${t.newBookingSub}'}',
                style: km(16, weight: w8, color: KmColors.purpleDark)),
          ),
        ]),
        const SizedBox(height: 10),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Text(t.bookingRoute(t.digits(o.workers), from, o.workers), style: km(21, weight: w8, height: 1.2)),
          ),
          const SizedBox(width: 8),
          Text(t.money(o.fare), style: km(28, weight: w8, color: KmColors.orangeText, height: 1.1)),
        ]),
        const SizedBox(height: 6),
        Text(details, style: km(16, color: KmColors.textSecondary)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            flex: 2,
            child: BigButton(
              label: t.acceptRide,
              height: 60,
              fontSize: 22,
              busy: _busy,
              onTap: () => _do(() => st.repo.answerRide(o.rideId, accept: true), done: t.rideAccepted),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: BigButton(
              label: t.rideNo,
              height: 60,
              fontSize: 22,
              color: KmColors.neutral,
              textColor: KmColors.text,
              onTap: _busy ? null : () => _do(() => st.repo.answerRide(o.rideId, accept: false)),
            ),
          ),
        ]),
      ]),
    );
  }

  List<Widget> _tripPart(L t, AppState st, Trip trip) {
    final done = trip.stops.where((s) => s.ticked).length;
    return [
      Row(children: [
        Expanded(child: StepLabel(t.currentTrip, t.currentTripSub)),
        Text(t.stopsDone(t.digits(done), t.digits(trip.stops.length)),
            style: km(16, weight: w8, color: KmColors.green)),
      ]),
      KmBox(
        radius: 22,
        borderColor: KmColors.border,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Column(children: [
          for (final (i, s) in trip.stops.indexed) ...[
            if (i > 0) const Divider(height: 1, color: KmColors.border),
            _stopRow(t, st, trip, s),
          ],
        ]),
      ),
      Text('${t.tickNote}${t.tickNoteSub.isEmpty ? '' : ' ${t.tickNoteSub}'}',
          style: km(15, color: KmColors.textSecondary)),
    ];
  }

  Widget _stopRow(L t, AppState st, Trip trip, TripStop s) {
    final name = s.label.isNotEmpty ? s.label : st.villageName(s.villageId);
    final sub = s.isDrop
        ? '${t.stopDropAll}${t.stopDropAllSub.isEmpty ? '' : ' · ${t.stopDropAllSub}'}'
        : [t.stopWorkers(t.digits(s.workers), s.workers), if (s.waiting > 0) t.stopWaiting(t.digits(s.waiting))].join(' · ');
    return Semantics(
      checked: s.ticked,
      button: true,
      label: '$name, $sub',
      excludeSemantics: true,
      child: InkWell(
        onTap: _busy
            ? null
            : () {
                HapticFeedback.selectionClick();
                _do(() async {
                  final status = await st.repo.tickStop(trip.rideId, s.seq, ticked: !s.ticked);
                  if (status == 'done' && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(topSnack(context,
                        content: Text(t.tripDone(t.digits(trip.fare)), style: km(18, color: Colors.white))));
                  }
                });
              },
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 68),
          child: Row(children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: s.ticked ? KmColors.green : KmColors.card,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: s.ticked ? KmColors.green : KmColors.border, width: 3),
              ),
              child: s.ticked ? const Center(child: Ico(KmIcon.check, size: 24, color: Colors.white)) : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: TwoLine(name, sub,
                  style: km(19, weight: w8), subStyle: km(15, color: KmColors.textSecondary)),
            ),
            if (s.at != null)
              Text(clock(t, s.at!), style: km(16, weight: w8, color: KmColors.textSecondary)),
          ]),
        ),
      ),
    );
  }

  Widget _tile(String label, String value, Color bg, Color fg) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: km(15, weight: w8, color: fg)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: km(32, weight: w8, color: fg, height: 1.1)),
          ),
        ]),
      );
}

/// Driver sign-up, or "Change my vehicle": type, seats, number, rate per km.
class VehicleForm extends StatefulWidget {
  const VehicleForm({super.key, this.start, required this.onSaved});
  final Vehicle? start;
  final VoidCallback onSaved;

  @override
  State<VehicleForm> createState() => _VehicleFormState();
}

class _VehicleFormState extends State<VehicleForm> {
  late String _type = widget.start?.type ?? 'pickup';
  int? _seats;
  int? _rate;
  late final _number = TextEditingController(text: widget.start?.number ?? '');
  bool _numberWrong = false;
  bool _busy = false;

  static final _numberShape = RegExp(r'^[A-Z]{2}[0-9]{1,2}[A-Z]{0,3}[0-9]{1,4}$');

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  int _maxSeats(AppState st, String type) =>
      ((st.settings.values['vehicle_seats'] as Map)[type] as num).toInt();

  Future<void> _save(AppState st) async {
    final t = L.of(context);
    final number = _number.text.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    if (!_numberShape.hasMatch(number)) {
      setState(() => _numberWrong = true);
      return;
    }
    setState(() {
      _numberWrong = false;
      _busy = true;
    });
    final ok = await guard(context, () async {
      await st.repo.saveVehicle(Vehicle(
          type: _type,
          seats: _seats ?? _maxSeats(st, _type),
          number: number,
          ratePerKm: _rate ?? st.settings.integer('fare_per_km_start')));
      return true;
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok != true) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(topSnack(context, content: Text(t.vehicleSaved, style: km(18, color: Colors.white))));
    widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final t = L.of(context);
    final st = context.watch<AppState>();
    final s = st.settings;
    final maxSeats = _maxSeats(st, _type);
    _seats ??= widget.start?.type == _type ? widget.start!.seats : maxSeats;
    _seats = _seats!.clamp(1, maxSeats);
    final minRate = s.integer('fare_per_km_min');
    final maxRate = s.integer('fare_per_km_max');
    _rate ??= (widget.start?.ratePerKm ?? s.integer('fare_per_km_start')).clamp(minRate, maxRate);
    final example = (_rate! * 10).clamp(s.integer('fare_minimum'), 1 << 30);

    Widget typeTile(String type, String name, KmIcon icon) {
      final on = _type == type;
      return Expanded(
        child: KmBox(
          minHeight: 120,
          radius: 20,
          color: on ? KmColors.purpleLight : KmColors.card,
          borderColor: on ? KmColors.purple : KmColors.border,
          borderWidth: on ? 3 : 2,
          button: true,
          selected: on,
          semanticLabel: name,
          onTap: () => setState(() {
            _type = type;
            _seats = _maxSeats(st, type);
          }),
          padding: const EdgeInsets.all(8),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Ico(icon, size: 40, color: KmColors.purpleDark),
            const SizedBox(height: 6),
            Text(name, style: km(19, weight: w8)),
            Text(t.vehicleSeatsUpTo(t.digits(_maxSeats(st, type)), _maxSeats(st, type)),
                textAlign: TextAlign.center, style: km(13, color: KmColors.textSecondary)),
          ]),
        ),
      );
    }

    return KmScreen(
      header: KmHeader(title: t.vehicleTitle, sub: t.vehicleTitleSub, speak: t.speakVehicle),
      gap: 14,
      children: [
        StepLabel(t.vehicleStepType, t.vehicleStepTypeSub),
        Row(children: [
          typeTile('auto', t.vehicleAuto, KmIcon.auto),
          const SizedBox(width: 10),
          typeTile('pickup', t.vehiclePickup, KmIcon.pickup),
          const SizedBox(width: 10),
          typeTile('trolley', t.vehicleTrolley, KmIcon.trolley),
        ]),
        StepLabel(t.vehicleStepSeats, t.vehicleStepSeatsSub),
        _Stepper(
          value: t.digits(_seats!),
          onMinus: _seats! > 1 ? () => setState(() => _seats = _seats! - 1) : null,
          onPlus: _seats! < maxSeats ? () => setState(() => _seats = _seats! + 1) : null,
          minusLabel: t.fewer,
          plusLabel: t.more,
        ),
        StepLabel(t.vehicleStepNumber, t.vehicleStepNumberSub),
        TextField(
          controller: _number,
          textCapitalization: TextCapitalization.characters,
          style: km(26, weight: w8),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9 -]')),
            LengthLimitingTextInputFormatter(14),
          ],
          decoration: InputDecoration(
            hintText: t.vehicleNumberHint,
            hintStyle: km(20, color: KmColors.textSecondary),
            errorText: _numberWrong ? t.vehicleNumberWrong : null,
            errorStyle: km(15, color: KmColors.red),
            filled: true,
            fillColor: KmColors.card,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: KmColors.border, width: 2),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: KmColors.purple, width: 3),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: KmColors.red, width: 2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(color: KmColors.red, width: 3),
            ),
          ),
        ),
        StepLabel(t.vehicleStepRate, t.vehicleStepRateSub),
        _Stepper(
          value: t.perKm(t.money(_rate!)),
          onMinus: _rate! > minRate ? () => setState(() => _rate = _rate! - 1) : null,
          onPlus: _rate! < maxRate ? () => setState(() => _rate = _rate! + 1) : null,
          minusLabel: '-₹1',
          plusLabel: '+₹1',
        ),
        Text(t.vehicleRateExample(t.money(example), t.money(s.integer('fare_minimum'))),
            textAlign: TextAlign.center, style: km(16, weight: w6, color: KmColors.textSecondary)),
      ],
      bottom: [
        BigButton(
          label: t.vehicleSave,
          sub: t.vehicleSaveSub,
          icon: KmIcon.check,
          color: KmColors.purple,
          busy: _busy,
          onTap: () => _save(st),
        ),
      ],
    );
  }
}

/// Big − value + row.
class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.value,
    required this.onMinus,
    required this.onPlus,
    required this.minusLabel,
    required this.plusLabel,
  });
  final String value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  final String minusLabel;
  final String plusLabel;

  @override
  Widget build(BuildContext context) {
    Widget square(String label, KmIcon icon, Color bg, Color fg, VoidCallback? onTap) => SizedBox(
          width: 72,
          child: KmBox(
            height: 72,
            radius: 18,
            color: onTap == null ? KmColors.neutral : bg,
            button: true,
            onTap: onTap,
            semanticLabel: label,
            child: Center(child: Ico(icon, size: 32, color: onTap == null ? KmColors.textSecondary : fg)),
          ),
        );
    return KmBox(
      borderColor: KmColors.border,
      radius: 22,
      padding: const EdgeInsets.all(10),
      child: Row(children: [
        square(minusLabel, KmIcon.minus, KmColors.neutral, KmColors.text, onMinus),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(value, style: km(38, weight: w8, color: KmColors.purpleDark, height: 1.1)),
              ),
            ),
          ),
        ),
        square(plusLabel, KmIcon.plus, KmColors.purple, Colors.white, onPlus),
      ]),
    );
  }
}
