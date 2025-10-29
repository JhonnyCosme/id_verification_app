import 'package:temp_id_verification_app/services/mrz_validator.dart';

// This is a debug script — allow prints here
// ignore_for_file: avoid_print

int _charValue(String c) {
  const digits = '0123456789';
  if (digits.contains(c)) return int.parse(c);
  if (c == '<') return 0;
  final code = c.codeUnitAt(0);
  if (code >= 65 && code <= 90) return code - 55;
  if (code >= 97 && code <= 122) return code - 87;
  return 0;
}

// ignore: unused_element
int _computeCheckDigit(String input) {
  final weights = [7, 3, 1];
  var sum = 0;
  for (var i = 0; i < input.length; i++) {
    final val = _charValue(input[i]);
    sum += val * weights[i % 3];
  }
  return sum % 10;
}

void main() {
  final mrz = '''P<UTOERIKSSON<<ANNA<MARIA<<<<<<<<<<<<<<<<<<<
L898902C36UTO7408122F1204159ZE184226B<<<<<10''';
  final r = parseAndValidateMrz(mrz);
  print('Result:');
  print(r);

  final lines = mrz
      .replaceAll('\r', '')
      .split('\n')
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty)
      .toList();
  final line2 = lines[1];
  print('Line2 length: ${line2.length}');
  for (var i = 0; i < line2.length; i++) {
    print('i$i: ${line2[i]}');
  }
  final documentNumber = line2.substring(0, 9);
  final docNumberCheck = line2[9];
  final dob = line2.substring(13, 19);
  final dobCheck = line2[19];
  final expiry = line2.substring(21, 27);
  final expiryCheck = line2[27];
  final optional = line2.substring(28, 42);
  final compositeCheck = line2[43];
  final compositeStr = documentNumber +
      docNumberCheck +
      optional +
      dob +
      dobCheck +
      expiry +
      expiryCheck;
  print('compositeStr: $compositeStr');
  print('expected compositeCheck: $compositeCheck');
  final weights = [7, 3, 1];
  var sum = 0;
  for (var i = 0; i < compositeStr.length; i++) {
    final ch = compositeStr[i];
    final val = _charValue(ch);
    final w = weights[i % 3];
    final prod = val * w;
    //print('i:$i ch:$ch val:$val w:$w prod:$prod');
    sum += prod;
  }
  print('sum: $sum');
  print('calc composite: ${sum % 10}');

  // Try alternative ordering commonly used: docNumber+docCheck+dob+dobCheck+expiry+expiryCheck+optional
  final alt = documentNumber +
      docNumberCheck +
      dob +
      dobCheck +
      expiry +
      expiryCheck +
      optional;
  var sum2 = 0;
  for (var i = 0; i < alt.length; i++) {
    sum2 += _charValue(alt[i]) * weights[i % 3];
  }
  print('alt compositeStr: $alt');
  print('alt calc: ${sum2 % 10}');
}
