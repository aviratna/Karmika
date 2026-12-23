/// A refusal from the server rules (supabase/migrations/..._server_rules.sql)
/// or a network problem, in a form the screens can turn into words.
enum KmProblem {
  network,
  notSignedIn,
  blocked,
  limits,
  notOpen,
  notYours,
  wrongTime,
  needLocation,

  /// The login code could not be sent by SMS (SMS not set up for this number yet).
  smsNotReady,

  /// Too many login codes asked for in a short time.
  tooManyCodes,
  other,
}

class KmError implements Exception {
  KmError(this.problem, [this.detail = '']);
  final KmProblem problem;
  final String detail;

  /// Error codes sent by the server functions.
  static KmProblem fromCode(String? code, String message) {
    switch (code) {
      case 'KM001':
        return KmProblem.notSignedIn;
      case 'KM002':
        return KmProblem.blocked;
      case 'KM003':
        return message.contains('location') ? KmProblem.needLocation : KmProblem.limits;
      case 'KM004':
        return KmProblem.notOpen;
      case 'KM009':
        return KmProblem.notYours;
      case 'KM010':
        return KmProblem.wrongTime;
      default:
        return KmProblem.other;
    }
  }

  @override
  String toString() => 'KmError($problem, $detail)';
}
