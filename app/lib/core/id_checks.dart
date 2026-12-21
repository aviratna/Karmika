/// Checks used to keep Aadhaar numbers out of the app.
///
/// The e-Shram UAN and the Aadhaar number are both 12 digits, so a worker may
/// type the wrong one. Aadhaar numbers never start with 0 or 1 and end with a
/// Verhoeff check digit. When a typed number matches that pattern we warn the
/// worker before saving. (About 1 in 12 real UANs will also match by chance,
/// so this is a warning, not a block.)
library;

const _d = [
  [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
  [1, 2, 3, 4, 0, 6, 7, 8, 9, 5],
  [2, 3, 4, 0, 1, 7, 8, 9, 5, 6],
  [3, 4, 0, 1, 2, 8, 9, 5, 6, 7],
  [4, 0, 1, 2, 3, 9, 5, 6, 7, 8],
  [5, 9, 8, 7, 6, 0, 4, 3, 2, 1],
  [6, 5, 9, 8, 7, 1, 0, 4, 3, 2],
  [7, 6, 5, 9, 8, 2, 1, 0, 4, 3],
  [8, 7, 6, 5, 9, 3, 2, 1, 0, 4],
  [9, 8, 7, 6, 5, 4, 3, 2, 1, 0],
];
const _p = [
  [0, 1, 2, 3, 4, 5, 6, 7, 8, 9],
  [1, 5, 7, 6, 2, 8, 3, 0, 9, 4],
  [5, 8, 0, 3, 7, 9, 6, 1, 4, 2],
  [8, 9, 1, 6, 0, 4, 3, 5, 2, 7],
  [9, 4, 5, 3, 1, 2, 6, 8, 7, 0],
  [4, 2, 8, 6, 5, 7, 3, 9, 0, 1],
  [2, 7, 9, 3, 8, 0, 6, 4, 1, 5],
  [7, 0, 4, 6, 9, 1, 3, 2, 5, 8],
];

bool verhoeffValid(String digits) {
  var c = 0;
  final rev = digits.split('').reversed.toList();
  for (var i = 0; i < rev.length; i++) {
    final n = int.tryParse(rev[i]);
    if (n == null) return false;
    c = _d[c][_p[i % 8][n]];
  }
  return c == 0;
}

/// True if [digits] has the shape of an Aadhaar number.
bool looksLikeAadhaar(String digits) =>
    RegExp(r'^[2-9][0-9]{11}$').hasMatch(digits) && verhoeffValid(digits);

bool isTwelveDigits(String s) => RegExp(r'^[0-9]{12}$').hasMatch(s);
