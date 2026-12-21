import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'models.dart';
import 'settings.dart';

/// Everything the screens need from the server. For now [DemoRepository]
/// answers from sample files; the backend step adds a Supabase version.
abstract class Repository {
  Future<Settings> loadSettings();
  Future<List<WorkType>> loadWorkTypes();
  Future<List<JobOffer>> loadJobOffers();
  Future<void> saveAlertWorkTypes(Set<String> workTypeIds);
  Future<void> acceptJob(String jobId);
  Future<void> declineJob(String jobId);
  Future<String> postJob(JobRequest request);
}

class DemoRepository implements Repository {
  Future<dynamic> _json(String name) async =>
      jsonDecode(await rootBundle.loadString('assets/demo/$name.json'));

  @override
  Future<Settings> loadSettings() async =>
      Settings(Map<String, dynamic>.from(await _json('settings') as Map));

  @override
  Future<List<WorkType>> loadWorkTypes() async {
    final list = (await _json('work_types') as List)
        .map((e) => WorkType.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.sort.compareTo(b.sort));
    return list;
  }

  @override
  Future<List<JobOffer>> loadJobOffers() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return (await _json('jobs') as List)
        .map((e) => JobOffer.fromDemoJson(e as Map<String, dynamic>, today))
        .toList();
  }

  @override
  Future<void> saveAlertWorkTypes(Set<String> workTypeIds) async {}

  @override
  Future<void> acceptJob(String jobId) async {}

  @override
  Future<void> declineJob(String jobId) async {}

  @override
  Future<String> postJob(JobRequest request) async => 'demo-posted-job';
}
