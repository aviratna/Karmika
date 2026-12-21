/// Data shapes used by the screens. They mirror the database tables in
/// BUILD_GUIDE.md section 6; the backend step will fill them from Supabase.
library;

class WorkType {
  WorkType({
    required this.id,
    required this.names,
    required this.shortNames,
    required this.icon,
    required this.category,
    required this.sort,
  });

  final String id;
  final Map<String, String> names; // language code -> name
  final Map<String, String> shortNames;
  final String icon;
  final String category; // daily / permanent
  final int sort;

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
  });

  final String id;
  final String workTypeId;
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
  });

  final String workTypeId;
  final int workersNeeded;
  final int dayOffset; // 0 today, 1 tomorrow, 2 day after
  final int rate;
}
