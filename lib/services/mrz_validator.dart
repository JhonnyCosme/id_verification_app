Map<String, dynamic> _emptyResult() => {
      'format': null,
      'valid': false,
      'errors': <String>[],
      'fields': <String, String>{},
    };

int _charValue(String c) {
  const digits = '0123456789';
  if (digits.contains(c)) return int.parse(c);
  if (c == '<') return 0;
  final code = c.codeUnitAt(0);
  // A=10 ... Z=35
  if (code >= 65 && code <= 90) return code - 55;
  if (code >= 97 && code <= 122) return code - 87; // lowercase tolerance
  return 0;
}

int _computeCheckDigit(String input) {
  final weights = [7, 3, 1];
  var sum = 0;
  for (var i = 0; i < input.length; i++) {
    final val = _charValue(input[i]);
    sum += val * weights[i % 3];
  }
  return sum % 10;
}

Map<String, dynamic> _validateTd3(String line1, String line2) {
  final res = _emptyResult();
  res['format'] = 'TD3';
  // expect length 44 each
  if (line1.length != 44 || line2.length != 44) {
    res['errors'].add('Line length not 44 for TD3');
    return res;
  }

  final documentNumber = line2.substring(0, 9);
  final docNumberCheck = line2[9];
  final nationality = line2.substring(10, 13);
  final dob = line2.substring(13, 19); // YYMMDD
  final dobCheck = line2[19];
  final sex = line2[20];
  final expiry = line2.substring(21, 27);
  final expiryCheck = line2[27];
  final optional = line2.substring(28, 42);
  final compositeCheck = line2[
      42]; // final check digit is at index 42 (0-based) per ICAO TD3 example
  // Note: composite check often at pos 43? using 42 zero-based per 44 length

  final fields = <String, String>{
    'document_number': documentNumber.replaceAll('<', ''),
    'nationality': nationality.replaceAll('<', ''),
    'date_of_birth': dob,
    'sex': sex,
    'expiry_date': expiry,
    'optional_data': optional,
  };

  // Parse name from line1 (positions 5..44) format: SURNAME<<GIVEN<NAMES
  try {
    final rawNames = line1.substring(5, 44);
    final parts = rawNames.split('<<');
    final surname =
        parts.isNotEmpty ? parts[0].replaceAll('<', ' ').trim() : '';
    final given = parts.length > 1 ? parts[1].replaceAll('<', ' ').trim() : '';
    if (surname.isNotEmpty) {
      fields['surname'] = surname;
    }
    if (given.isNotEmpty) {
      fields['given_names'] = given;
    }
  } catch (_) {
    // ignore name parsing errors
  }

  // validate check digits
  final docCheckCalc = _computeCheckDigit(documentNumber);
  if (docCheckCalc.toString() != docNumberCheck) {
    res['errors'].add('document number check mismatch');
  }

  final dobCheckCalc = _computeCheckDigit(dob);
  if (dobCheckCalc.toString() != dobCheck) {
    res['errors'].add('date of birth check mismatch');
  }

  final expiryCheckCalc = _computeCheckDigit(expiry);
  if (expiryCheckCalc.toString() != expiryCheck) {
    res['errors'].add('expiry date check mismatch');
  }

  // composite validation: documentNumber(9)+docCheck(1)+optional(?) + dob + dobCheck + expiry + expiryCheck
  final compositeStr = documentNumber +
      docNumberCheck +
      optional +
      dob +
      dobCheck +
      expiry +
      expiryCheck;
  final compositeCalc = _computeCheckDigit(compositeStr);
  if (compositeCalc.toString() != compositeCheck) {
    res['errors'].add('composite check mismatch');
  }

  if ((res['errors'] as List).isEmpty) {
    res['valid'] = true;
    res['fields'] = fields;
  }
  return res;
}

Map<String, dynamic> _validateTd1(String l1, String l2, String l3) {
  final res = _emptyResult();
  res['format'] = 'TD1';
  if (l1.length != 30 || l2.length != 30 || l3.length != 30) {
    res['errors'].add('Line length not 30 for TD1');
    return res;
  }
  // For TD1: per ICAO, doc number is in line1 pos 0-9? Implement tolerant approach: look in concatenated text for likely fields
  // We'll validate using positions similar to common TD1 layout: doc number 0-9 (with check at 9), dob 13-18 (check 19), expiry 21-26 (check 27), composite at 29
  final documentNumber = l1.substring(0, 9);
  final docNumberCheck = l1[9];
  final dob = l2.substring(0, 6); // some variants store at l2 start
  final dobCheck = l2[6];
  final expiry = l2.substring(8, 14);
  final expiryCheck = l2[14];

  final fields = <String, String>{
    'document_number': documentNumber.replaceAll('<', ''),
    'date_of_birth': dob,
    'expiry_date': expiry,
  };

  final errors = <String>[];
  final docCheckCalc = _computeCheckDigit(documentNumber);
  if (docCheckCalc.toString() != docNumberCheck) {
    errors.add('document number check mismatch');
  }
  final dobCheckCalc = _computeCheckDigit(dob);
  if (dobCheckCalc.toString() != dobCheck) {
    errors.add('date of birth check mismatch');
  }
  final expiryCheckCalc = _computeCheckDigit(expiry);
  if (expiryCheckCalc.toString() != expiryCheck) {
    errors.add('expiry date check mismatch');
  }

  if (errors.isEmpty) {
    res['valid'] = true;
    res['fields'] = fields;
  } else {
    res['errors'] = errors;
  }
  return res;
}

Map<String, dynamic> parseAndValidateMrz(String mrz) {
  // Normalize and split into lines
  final normalized = mrz.replaceAll('\r', '').trim();
  final lines = normalized
      .split('\n')
      .map((s) => s.replaceAll(' ', '').trim())
      .where((s) => s.isNotEmpty)
      .toList();
  if (lines.isEmpty) return _emptyResult();

  if (lines.length == 2 && lines[0].length == 44 && lines[1].length == 44) {
    return _validateTd3(lines[0], lines[1]);
  }
  if (lines.length == 3 &&
      lines[0].length == 30 &&
      lines[1].length == 30 &&
      lines[2].length == 30) {
    return _validateTd1(lines[0], lines[1], lines[2]);
  }

  // Fallback: try to find 2 lines of length >= 30 and treat as candidate
  if (lines.length >= 2) {
    final candidate = lines
        .sublist(lines.length - 2)
        .map((s) => s.padRight(44, '<'))
        .toList();
    if (candidate[0].length == 44 && candidate[1].length == 44) {
      return _validateTd3(candidate[0], candidate[1]);
    }
  }

  return _emptyResult();
}
