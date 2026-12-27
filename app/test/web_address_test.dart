import 'package:flutter_test/flutter_test.dart';
import 'package:kaam_mitra/main.dart';

void main() {
  test('signed-up person: a refreshed address opens that screen', () {
    expect(startRedirect('/home', '/responses'), isNull);
    expect(startRedirect('/home', '/check-in'), isNull);
  });

  test('not finished starting: any address goes to the open start step', () {
    expect(startRedirect('/language', '/responses'), '/language');
    expect(startRedirect('/login', '/home'), '/login');
    expect(startRedirect('/signup', '/my-jobs'), '/signup');
    expect(startRedirect('/signup?edit=1', '/home'), '/signup?edit=1');
  });

  test('the start steps themselves are not redirected', () {
    expect(startRedirect('/login', '/otp'), isNull);
    expect(startRedirect('/language', '/login'), isNull);
    expect(startRedirect('/signup', '/signup'), isNull);
  });
}
