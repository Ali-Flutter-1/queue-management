/// Pakistan mobile numbers, shared by the app and the server so both
/// normalise the same way (the server is the one that trusts the result).
library;

/// Accepts "0300 1234567", "300 1234567" or "+92 300 1234567" and returns
/// the local form "03001234567". Other input comes back as its digits.
String normalizePkPhone(String input) {
  final digits = input.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('92') && digits.length == 12) {
    return '0${digits.substring(2)}';
  }
  if (digits.length == 10 && digits.startsWith('3')) return '0$digits';
  return digits;
}

/// A normalised Pakistani mobile number: 03 followed by 9 digits.
bool isValidPkMobile(String normalized) => RegExp(r'^03\d{9}$').hasMatch(normalized);

/// "03001234567" → "+92 300 1234567" for display.
String displayPkPhone(String local) =>
    local.length == 11 && local.startsWith('0') ? '+92 ${local.substring(1, 4)} ${local.substring(4)}' : local;
