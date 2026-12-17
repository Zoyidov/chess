/// Uzbek phone numbers: +998 ## ### ## ##.
library;

import 'package:flutter/services.dart';

/// A phone account signs in with its number and a password. Firebase has
/// no such sign-in, so the number is stored as the account's email at this
/// made-up domain (no mail is ever sent there). The email is unique, so one
/// number belongs to one account.
const String kPhoneEmailDomain = 'phone.jschess.app';

/// Shortest password Firebase accepts.
const int kMinPasswordLength = 6;

/// The sign-in email for [digits] (`998...`).
String phoneEmail(String digits) => '$digits@$kPhoneEmailDomain';

/// The digits (`998...`) of a phone account's sign-in email, else null.
String? phoneFromEmail(String? email) {
  if (email == null) return null;
  final String e = email.trim().toLowerCase();
  if (!e.endsWith('@$kPhoneEmailDomain')) return null;
  return uzPhoneDigits(e.substring(0, e.indexOf('@')));
}

/// The account (by phone) that may see the engine's best move during play.
const String kBestMovePhone = '998912719555';

/// Local digits after +998.
const int kUzLocalDigits = 9;

/// `998XXXXXXXXX` for a full Uzbek number, typed with or without +998,
/// spaces or dashes; null when it isn't one.
String? uzPhoneDigits(String input) {
  String d = input.replaceAll(RegExp(r'[^0-9]'), '');
  if (d.length == kUzLocalDigits + 3 && d.startsWith('998')) {
    d = d.substring(3);
  }
  if (d.length != kUzLocalDigits || d.startsWith('0')) return null;
  return '998$d';
}

/// `## ### ## ##` for up to nine local digits.
String formatUzLocal(String digits) {
  final StringBuffer b = StringBuffer();
  for (int i = 0; i < digits.length && i < kUzLocalDigits; i++) {
    if (i == 2 || i == 5 || i == 7) b.write(' ');
    b.write(digits[i]);
  }
  return b.toString();
}

/// `+998 91 271 95 55` for `998912719555` (or the nine local digits).
String formatUzPhone(String digits) {
  final String d = digits.replaceAll(RegExp(r'[^0-9]'), '');
  final String local = d.length > kUzLocalDigits && d.startsWith('998')
      ? d.substring(3)
      : d;
  return '+998 ${formatUzLocal(local)}';
}

/// Keeps a field to nine digits shown as `## ### ## ##`; the +998 is drawn
/// beside the field. Pasting a full +998 number keeps its last nine digits.
class UzPhoneFormatter extends TextInputFormatter {
  const UzPhoneFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String d = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (d.length > kUzLocalDigits && d.startsWith('998')) d = d.substring(3);
    if (d.length > kUzLocalDigits) d = d.substring(0, kUzLocalDigits);
    final String text = formatUzLocal(d);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
