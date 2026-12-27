/// Data shapes used by the screens. They mirror the database tables in
/// BUILD_GUIDE.md section 6; the backend step will fill them from Supabase.
library;

import '../core/india_time.dart';

class WorkType {
  WorkType({
    required this.id,
    required this.names,
    required this.shortNames,
    required this.icon,
    required this.category,
    required this.sort,
    this.group = 'farm',
  });

  final String id;
  final Map<String, String> names; // language code -> name
  final Map<String, String> shortNames;
  final String icon;
  final String category; // daily / permanent
  final int sort;

  /// farm / driving / building / home_shop / other
  final String group;
  bool get isOther => id == WorkType.otherId;

  /// The work type where the farmer types the work in their own words.
  static const otherId = 'other';

  String name(String lang) => names[lang] ?? names['en'] ?? id;
  String shortName(String lang) => shortNames[lang] ?? name(lang);

  factory WorkType.fromJson(Map<String, dynamic> j) => WorkType(
        id: j['id'] as String,
        names: {
          'mr': j['name_mr'] as String,
          'hi': j['name_hi'] as String,
          'en': j['name_en'] as String,
        },
        shortNames: {
          'mr': (j['short_mr'] ?? j['name_mr']) as String,
          'hi': (j['short_hi'] ?? j['name_hi']) as String,
          'en': (j['short_en'] ?? j['name_en']) as String,
        },
        icon: j['icon'] as String,
        category: j['category'] as String,
        sort: (j['sort'] as num).toInt(),
        group: (j['grp'] ?? 'farm') as String,
      );
}

/// A job as a worker sees it in an alert.
class JobOffer {
  JobOffer({
    required this.id,
    required this.workTypeId,
    required this.workersNeeded,
    required this.date,
    required this.startHour,
    required this.startMinute,
    required this.rate,
    required this.village,
    required this.distanceKm,
    required this.farmerName,
    required this.farmerRating,
    required this.farmerPhone,
    this.workTitle,
    this.description,
    this.workersTaken = 0,
    this.previousRate,
    this.bidClosesAt,
    this.myBid,
    this.myBidRejected = false,
  });

  /// The pay before the farmer raised it (shown as "Pay raised ₹400 → ₹450"
  /// while the raise is recent). Null: not raised.
  final int? previousRate;

  /// Bids are open until then (India time). Null: no bids on this job.
  final DateTime? bidClosesAt;

  /// The rate this worker asked; [myBidRejected] once the farmer said no.
  final int? myBid;
  final bool myBidRejected;

  /// Workers who already said yes.
  final int workersTaken;

  /// Places still open for this job.
  int get placesLeft => (workersNeeded - workersTaken).clamp(0, workersNeeded);

  final String id;
  final String workTypeId;

  /// The farmer's own words for "Other work" (and an optional note).
  final String? workTitle;
  final String? description;
  final int workersNeeded;
  final DateTime date;
  final int startHour;
  final int startMinute;
  final int rate;
  final String village;
  final double distanceKm;
  final String farmerName;
  final double farmerRating;
  final String farmerPhone;

  factory JobOffer.fromDemoJson(Map<String, dynamic> j, DateTime today) {
    final t = (j['start_time'] as String).split(':');
    return JobOffer(
      id: j['id'] as String,
      workTypeId: j['work_type_id'] as String,
      workersNeeded: (j['workers_needed'] as num).toInt(),
      date: today.add(Duration(days: (j['day_offset'] as num).toInt())),
      startHour: int.parse(t[0]),
      startMinute: int.parse(t[1]),
      rate: (j['rate'] as num).toInt(),
      village: j['village'] as String,
      distanceKm: (j['distance_km'] as num).toDouble(),
      farmerName: j['farmer_name'] as String,
      farmerRating: (j['farmer_rating'] as num).toDouble(),
      farmerPhone: j['farmer_phone'] as String,
      workTitle: j['work_title'] as String?,
      description: j['description'] as String?,
      workersTaken: (j['workers_taken'] as num?)?.toInt() ?? 0,
      previousRate: (j['previous_rate'] as num?)?.toInt(),
      bidClosesAt: j['bid_closes_hours'] == null
          ? null
          : indiaNow().add(Duration(minutes: ((j['bid_closes_hours'] as num) * 60).round())),
    );
  }
}

/// What a farmer fills in on screen 5.
class JobRequest {
  JobRequest({
    required this.workTypeId,
    required this.workersNeeded,
    required this.dayOffset,
    required this.rate,
    this.workTitle,
    this.description,
    this.startTime,
  });

  final String workTypeId;
  final int workersNeeded;
  final int dayOffset; // 0 today, 1 tomorrow, 2 day after
  final int rate;

  /// "HH:MM" India time; null: the default_start_time setting.
  final String? startTime;

  /// For "Other work": what the work is, and an optional description.
  final String? workTitle;
  final String? description;
}

/// A farmer's own posted job (screens 6, 20, 22).
class PostedJob {
  PostedJob({
    required this.id,
    required this.workTypeId,
    required this.workersNeeded,
    required this.date,
    required this.startHour,
    required this.startMinute,
    required this.rate,
    required this.village,
    required this.startCodeSecret,
    this.bidClosesAt,
    this.biddingAllowed = false,
    this.status = 'open',
    this.pinLat,
    this.pinLng,
    this.radiusM = 200,
    this.workTitle,
    this.description,
  });

  final String id;
  final String workTypeId;
  final String? workTitle;
  final String? description;
  final int workersNeeded;
  final DateTime date;
  int startHour; // can change: "Change price / time"
  int startMinute;
  int rate;
  final String village;
  final String startCodeSecret;

  /// Bids allowed, open until [bidClosesAt] (India time).
  bool biddingAllowed;
  DateTime? bidClosesAt;
  bool get bidsOpen => biddingAllowed && bidClosesAt != null && bidClosesAt!.isAfter(indiaNow());
  final String status; // open filled started finished
  final double? pinLat;
  final double? pinLng;
  final int radiusM;

  DateTime get startsAt =>
      DateTime(date.year, date.month, date.day, startHour, startMinute);
}

enum ResponseStatus { accepted, bid }

/// A worker who answered a job (screen 6).
class Responder {
  Responder({
    required this.workerId,
    required this.name,
    required this.rating,
    required this.distanceKm,
    required this.jobsDone,
    required this.phone,
    required this.status,
    this.bidAmount,
    this.rated = false,
    this.hasReceipt = false,
    this.groupSize = 1,
  });

  final String workerId;
  final String name;
  final double rating;
  final double distanceKm;
  final int jobsDone;
  final String phone;
  ResponseStatus status;
  final int? bidAmount;

  /// The farmer has already rated this worker for this job.
  final bool rated;

  /// The worker came and has a receipt (so can be rated).
  final bool hasReceipt;

  /// A contractor's group takes this many places (1 for one worker).
  final int groupSize;
}

/// How a worker was marked present (screen 22).
enum AttendMethod { code, qr, vehicle, manual, absent }

class AttendanceRow {
  AttendanceRow({
    required this.workerId,
    required this.name,
    required this.method,
    this.time,
    this.groupSize = 1,
    this.people = 0,
  });

  final String workerId;
  final String name;
  AttendMethod method;
  DateTime? time;

  /// A contractor's group size, and how many of them came.
  final int groupSize;
  final int people;

  bool get present => method != AttendMethod.absent;
}

/// Strikes for no-shows and late cancels (screen 10).
class StrikeStatus {
  StrikeStatus({required this.strikes, this.blockedUntil});
  final int strikes;
  final DateTime? blockedUntil;
  bool get blocked => blockedUntil != null && blockedUntil!.isAfter(indiaNow());
}

enum ComplaintCategory { pay, behave, app, idea }

enum ComplaintStatus { received, checking, solved }

class Complaint {
  Complaint({
    required this.id,
    required this.category,
    required this.status,
    required this.createdAt,
    this.note = '',
    this.message = '',
    this.jobId,
  });
  final String id;
  final ComplaintCategory category;
  final ComplaintStatus status;
  final DateTime createdAt;
  final String note; // short English note from the support team

  /// The person's own words (typed or spoken).
  final String message;
  final String? jobId;
}

enum ReceiptAnswer { pending, correct, wrong, auto }

/// End-of-work receipt for one worker (screen 23).
class WorkReceipt {
  WorkReceipt({
    required this.id,
    required this.jobId,
    required this.workerName,
    required this.workTypeId,
    required this.startAt,
    required this.endAt,
    required this.amount,
    required this.place,
    this.answer = ReceiptAnswer.pending,
    this.workTitle,
  });
  final String id;
  final String jobId;
  final String workerName;
  final String workTypeId;
  final String? workTitle;
  final DateTime startAt;
  final DateTime endAt;
  final int amount;
  final String place;
  ReceiptAnswer answer;

  Duration get worked => endAt.difference(startAt);
}

/// A GPS reading compared with the farm pin.
class FarmFix {
  FarmFix({required this.distanceM, required this.mocked, this.reading});
  final int distanceM;
  final bool mocked;

  /// The GPS reading this was measured from (sent to the server).
  final Object? reading;
}

/// What the server answered to a check-in (see check_in in the server rules).
class CheckInResult {
  CheckInResult(this.result, {this.triesLeft});

  /// checked_in, already_in, not_accepted, job_closed, too_early, too_late,
  /// sync_too_late, fake_gps, weak_gps, too_far, wrong_code, locked
  final String result;
  final int? triesLeft;

  /// No internet: the check-in is kept on the phone and sent later.
  static const saved = 'saved_on_phone';
  bool get savedOnPhone => result == saved;
  bool get ok => result == 'checked_in' || result == 'already_in' || savedOnPhone;
}

enum Face { good, ok, bad }

enum Side { worker, farmer }

class Village {
  Village(this.id, this.names, {this.taluka = const {}, this.district = const {}});
  final String id;
  final Map<String, String> names; // language code -> name
  final Map<String, String> taluka; // 'mr' and 'en'
  final Map<String, String> district;
  String name(String lang) => names[lang] ?? names['mr'] ?? id;

  /// "Hinganghat, Wardha" in Marathi for mr/hi, English for en.
  String area(String lang) {
    final key = lang == 'en' ? 'en' : 'mr';
    return [taluka[key] ?? taluka['en'] ?? '', district[key] ?? district['en'] ?? '']
        .where((x) => x.isNotEmpty)
        .join(', ');
  }
}

/// The worker's accepted job (check-in, cancel, receipt, rating).
class MyWork {
  MyWork({
    required this.jobId,
    required this.workTypeId,
    required this.startsAt,
    required this.rate,
    required this.villageId,
    required this.status,
    required this.farmerId,
    required this.farmerName,
    required this.farmerRating,
    required this.farmerPhone,
    required this.pinLat,
    required this.pinLng,
    required this.radiusM,
    this.checkedInAt,
    this.needsReconfirm = false,
    this.reconfirmReason,
    this.receiptId,
    this.receiptAnswer,
    this.ratedFarmer = false,
    this.workTitle,
    this.description,
    this.groupSize = 1,
  });
  final String jobId;
  final String? workTitle;
  final String? description;

  /// More than 1: a contractor bringing a group.
  final int groupSize;
  final String workTypeId;
  final DateTime startsAt;
  final int rate;
  final String? villageId;
  final String status; // open filled started finished
  final String farmerId;
  final String farmerName;
  final double farmerRating;
  final String farmerPhone;
  final double pinLat;
  final double pinLng;
  final int radiusM;
  final DateTime? checkedInAt;
  final bool needsReconfirm;

  /// Why: 'rate' (pay lowered) or 'time' (start time changed).
  final String? reconfirmReason;
  final String? receiptId;
  final ReceiptAnswer? receiptAnswer;
  final bool ratedFarmer;
  bool get finished => status == 'finished';
}

class UserProfile {
  UserProfile({
    required this.phone,
    this.name = '',
    this.villageId,
    this.villageOther,
    this.eShramUan,
    this.villageGone = false,
  });
  final String phone;
  String name;
  String? villageId;

  /// The saved village is no longer in the list (switched off or removed):
  /// the person is asked to choose it again.
  bool villageGone;

  /// Typed by the person when their village is not in the list.
  String? villageOther;
  bool get hasVillage => villageId != null || (villageOther ?? '').trim().isNotEmpty;

  /// Optional e-Shram Universal Account Number (12 digits). Never Aadhaar.
  String? eShramUan;
}

/// One job in the "My work" lists on the home screen: work the worker
/// accepted, or work the farmer asked for.
class MyJobItem {
  MyJobItem({
    required this.jobId,
    required this.workTypeId,
    required this.startsAt,
    required this.rate,
    required this.status,
    this.workTitle,
    this.villageId,
    this.workersNeeded = 0,
    this.accepted = 0,
    this.farmerName = '',
    this.checkedIn = false,
    this.receiptAnswer,
    this.groupSize = 1,
    this.cancelledByMe = false,
  });
  final String jobId;
  final String workTypeId;
  final String? workTitle;
  final DateTime startsAt;
  final int rate;

  /// The worker cancelled their place (kept in My work for a day).
  final bool cancelledByMe;

  /// open filled started finished cancelled expired ("expired": never
  /// started, long after its start time; shown as "Missed / over")
  final String status;
  final String? villageId;

  // Farmer's list
  final int workersNeeded;
  final int accepted;

  // Worker's list
  final String farmerName;
  final bool checkedIn;
  final ReceiptAnswer? receiptAnswer;

  /// More than 1: a group the contractor brings.
  final int groupSize;

  bool get active => !cancelledByMe && (status == 'open' || status == 'filled' || status == 'started');
}

/// An open job on the map (screen 8). The pin is near the farm, not on it.
class MapJob {
  MapJob({
    required this.jobId,
    required this.workTypeId,
    required this.rate,
    required this.startsAt,
    required this.placesLeft,
    required this.lat,
    required this.lng,
    required this.distanceKm,
    this.workTitle,
  });
  final String jobId;
  final String workTypeId;
  final String? workTitle;
  final int rate;
  final DateTime startsAt;
  final int placesLeft;
  final double lat;
  final double lng;
  final double distanceKm;
}

/// Workers in one village on the map: a count only, never names.
class MapVillage {
  MapVillage({
    required this.villageId,
    required this.workers,
    required this.lat,
    required this.lng,
    required this.distanceKm,
  });
  final String villageId;
  final int workers;
  final double lat;
  final double lng;
  final double distanceKm;
}

/// A driver's vehicle (screen 13 sign-up).
class Vehicle {
  Vehicle({required this.type, required this.seats, required this.number, required this.ratePerKm});
  final String type; // auto / pickup / trolley
  final int seats;
  final String number;
  final int ratePerKm;
}

/// A booking made to this driver, waiting for Accept / No.
class RideOffer {
  RideOffer({
    required this.rideId,
    required this.workers,
    required this.fare,
    required this.distanceKm,
    required this.pickupAt,
    this.fromLabel = '',
    this.fromVillageId,
    this.fromMeKm,
  });
  final String rideId;
  final int workers;
  final int fare;
  final double distanceKm;
  final DateTime pickupAt;
  final String fromLabel;
  final String? fromVillageId;
  final double? fromMeKm;
}

/// One stop of a trip. The last one is the farm (everyone gets down).
class TripStop {
  TripStop({
    required this.seq,
    required this.label,
    required this.workers,
    required this.isDrop,
    required this.ticked,
    required this.lat,
    required this.lng,
    this.villageId,
    this.at,
    this.waiting = 0,
  });
  final int seq;

  /// Workers who said "I'm at pickup" (pickup stops only).
  final int waiting;
  final String label;
  final String? villageId;
  final int workers;
  final bool isDrop;
  bool ticked;
  final double lat;
  final double lng;
  final DateTime? at;
}

/// The trip the driver is on (accepted or started).
class Trip {
  Trip({
    required this.rideId,
    required this.status,
    required this.fare,
    required this.pickupAt,
    required this.stops,
    this.bookerName = '',
    this.bookerPhone = '',
  });
  final String rideId;
  String status;
  final int fare;
  final DateTime pickupAt;
  final String bookerName;
  final String bookerPhone;
  final List<TripStop> stops;
}

/// Everything on the driver's screen.
class DriverHome {
  DriverHome({
    required this.online,
    required this.vehicle,
    required this.offers,
    required this.trip,
    required this.earnedToday,
    required this.tripsToday,
  });
  final bool online;
  final Vehicle? vehicle;
  final List<RideOffer> offers;
  final Trip? trip;
  final int earnedToday;
  final int tripsToday;
}

/// An online driver who can be booked (screen 11). Fare is at their own rate.
class RideDriver {
  RideDriver({
    required this.driverId,
    required this.name,
    required this.seats,
    required this.distanceKm,
    required this.minutesAway,
    required this.tripKm,
    required this.fare,
    this.rating,
  });
  final String driverId;
  final String name;
  final double? rating;
  final int seats;
  final double distanceKm;
  final int minutesAway;
  final double tripKm;
  final int fare;
}

/// The vehicle booked for a job, as the farmer, driver or a worker sees it.
class JobRide {
  JobRide({
    required this.rideId,
    required this.status,
    required this.pickupAt,
    required this.seats,
    required this.driverName,
    required this.vehicleType,
    required this.vehicleNumber,
    this.pickupVillageId,
    this.pickupLabel = '',
    this.fare,
    this.driverRating,
    this.driverPhone,
  });
  final String rideId;
  final String status; // requested accepted started done declined cancelled
  final DateTime pickupAt;
  final String? pickupVillageId;
  final String pickupLabel;
  final int seats;
  final int? fare;
  final String driverName;
  final double? driverRating;
  final String? driverPhone;
  final String vehicleType;
  final String vehicleNumber;

  bool get waiting => status == 'requested';
  bool get confirmed => status == 'accepted' || status == 'started';
}

/// Screen 12: where the vehicle is, the pickup, the farm and the driver.
class RideTrack {
  RideTrack({
    required this.rideId,
    required this.status,
    required this.pickupAt,
    required this.pickupLat,
    required this.pickupLng,
    required this.farmLat,
    required this.farmLng,
    required this.driverName,
    required this.vehicleType,
    required this.vehicleNumber,
    required this.vehicleSeats,
    required this.seats,
    this.pickupLabel = '',
    this.pickupVillageId,
    this.pickedUp = false,
    this.vehicleLat,
    this.vehicleLng,
    this.distanceKm,
    this.minutes,
    this.driverRating,
    this.driverPhone = '',
    this.iAmWaiting = false,
  });
  final String rideId;
  final String status;
  final DateTime pickupAt;
  final String pickupLabel;
  final String? pickupVillageId;
  final bool pickedUp;
  final double pickupLat;
  final double pickupLng;
  final double farmLat;
  final double farmLng;

  /// Null until the driver's phone shares a fresh position.
  final double? vehicleLat;
  final double? vehicleLng;
  final double? distanceKm;
  final int? minutes;
  final String driverName;
  final double? driverRating;
  final String driverPhone;
  final String vehicleType;
  final String vehicleNumber;
  final int vehicleSeats;
  final int seats;
  bool iAmWaiting;
}

/// Online vehicles of one type in one village on the map: a count only.
class MapVehicles {
  MapVehicles({
    required this.villageId,
    required this.type,
    required this.vehicles,
    required this.lat,
    required this.lng,
    required this.distanceKm,
  });
  final String villageId;
  final String type;
  final int vehicles;
  final double lat;
  final double lng;
  final double distanceKm;
}

/// A worker who cancelled their place (Who is coming, "Dropped out").
class Dropout {
  Dropout({required this.workerId, required this.name, required this.at, required this.reason, this.groupSize = 1});
  final String workerId;
  final String name;
  final DateTime at; // India time
  final String reason; // home ill other_work no_transport
  final int groupSize;
}
