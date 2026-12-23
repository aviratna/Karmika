// The login code cannot go out by SMS (real SMS not set up yet): the app
// says so plainly instead of "something went wrong".
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kaam_mitra/data/errors.dart';
import 'package:kaam_mitra/data/offline_store.dart';
import 'package:kaam_mitra/data/supabase_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show SupabaseClient;

SupabaseRepository _repoAnswering(int status, Map<String, dynamic> body) => SupabaseRepository(
    SupabaseClient('https://example.supabase.co', 'test-key',
        httpClient: MockClient((req) async => http.Response(jsonEncode(body), status,
            request: req, headers: {'content-type': 'application/json'}))),
    OfflineStore());

void main() {
  test('SMS provider failure: "SMS codes are not switched on for this number yet"', () async {
    final repo = _repoAnswering(500, {
      'code': 500,
      'error_code': 'sms_send_failed',
      'msg': 'Error sending confirmation OTP to provider: Authenticate',
    });
    await expectLater(repo.sendOtp('+919800000009'),
        throwsA(isA<KmError>().having((e) => e.problem, 'problem', KmProblem.smsNotReady)));
  });

  test('too many codes asked for', () async {
    final repo = _repoAnswering(429, {
      'code': 429,
      'error_code': 'over_sms_send_rate_limit',
      'msg': 'SMS rate limit exceeded',
    });
    await expectLater(repo.sendOtp('+919800000009'),
        throwsA(isA<KmError>().having((e) => e.problem, 'problem', KmProblem.tooManyCodes)));
  });

  test('no internet is still "no internet"', () async {
    final repo = SupabaseRepository(
        SupabaseClient('https://example.supabase.co', 'test-key',
            httpClient: MockClient((req) async => throw http.ClientException('Failed host lookup'))),
        OfflineStore());
    await expectLater(repo.sendOtp('+919800000009'),
        throwsA(isA<KmError>().having((e) => e.problem, 'problem', KmProblem.network)));
  });

  test('a test number gets its code without SMS', () async {
    final repo = _repoAnswering(200, {});
    await repo.sendOtp('+919800000001');
  });
}
