// Removed unused MRZ parser import

class DocumentData {
  final String documentNumber;
  final String firstName;
  final String lastName;
  final String dateOfBirth;
  final String expiryDate;
  final String nationality;
  final String documentType;
  final String gender;
  final String? address;
  final String? mrz;
  final String? facePhotoPath;
  final String? signaturePath;
  final String? documentImagePath;
  final String? visualOcrJson;
  final Map<String, double>? faceBoundingBox;
  final Map<String, dynamic> rawData;
  final bool? mrzValid;
  final Map<String, dynamic>? mrzParsed;

  DocumentData({
    required this.documentNumber,
    required this.firstName,
    required this.lastName,
    required this.dateOfBirth,
    required this.expiryDate,
    required this.nationality,
    required this.documentType,
    required this.gender,
    this.address,
    this.mrz,
    this.facePhotoPath,
    this.signaturePath,
    this.documentImagePath,
    this.visualOcrJson,
    this.faceBoundingBox,
    this.mrzValid,
    this.mrzParsed,
    required this.rawData,
  });

  factory DocumentData.fromJson(Map<String, dynamic> json) {
    return DocumentData(
      documentNumber: json['document_number'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      dateOfBirth: json['date_of_birth'] ?? '',
      expiryDate: json['expiry_date'] ?? '',
      nationality: json['nationality'] ?? '',
      documentType: json['document_type'] ?? '',
      gender: json['gender'] ?? '',
      address: json['address'],
      mrz: json['mrz'],
      facePhotoPath: json['face_photo_path'],
      signaturePath: json['signature_path'],
      documentImagePath: json['document_image_path'],
      visualOcrJson: json['visual_ocr_json'],
      faceBoundingBox: json['face_bounding_box'] != null
          ? Map<String, double>.from(json['face_bounding_box'])
          : null,
      mrzValid: json['mrz_valid'],
      mrzParsed: json['mrz_parsed'] != null
          ? Map<String, dynamic>.from(json['mrz_parsed'])
          : null,
      rawData: json,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'document_number': documentNumber,
      'first_name': firstName,
      'last_name': lastName,
      'date_of_birth': dateOfBirth,
      'expiry_date': expiryDate,
      'nationality': nationality,
      'document_type': documentType,
      'gender': gender,
      'address': address,
      'mrz': mrz,
      'face_photo_path': facePhotoPath,
      'signature_path': signaturePath,
      'document_image_path': documentImagePath,
      'visual_ocr_json': visualOcrJson,
      'face_bounding_box': faceBoundingBox,
      'mrz_valid': mrzValid,
      'mrz_parsed': mrzParsed,
      'raw_data': rawData,
    };
  }

  DocumentData copyWith({
    String? mrz,
    String? facePhotoPath,
    String? signaturePath,
    String? documentImagePath,
    String? visualOcrJson,
    Map<String, double>? faceBoundingBox,
    bool? mrzValid,
    Map<String, dynamic>? mrzParsed,
  }) {
    return DocumentData(
      documentNumber: documentNumber,
      firstName: firstName,
      lastName: lastName,
      dateOfBirth: dateOfBirth,
      expiryDate: expiryDate,
      nationality: nationality,
      documentType: documentType,
      gender: gender,
      address: address,
      mrz: mrz ?? this.mrz,
      facePhotoPath: facePhotoPath ?? this.facePhotoPath,
      signaturePath: signaturePath ?? this.signaturePath,
      documentImagePath: documentImagePath ?? this.documentImagePath,
      visualOcrJson: visualOcrJson ?? this.visualOcrJson,
      faceBoundingBox: faceBoundingBox ?? this.faceBoundingBox,
      mrzValid: mrzValid ?? this.mrzValid,
      mrzParsed: mrzParsed ?? this.mrzParsed,
      rawData: rawData,
    );
  }

  bool get isValid {
    return documentNumber.isNotEmpty &&
        firstName.isNotEmpty &&
        lastName.isNotEmpty &&
        dateOfBirth.isNotEmpty &&
        (mrz == null || mrzValid == true);
  }

  String get documentCategory {
    if (documentType.startsWith('P')) return 'Pasaporte';
    if (documentType.startsWith('I')) return 'Tarjeta de Identidad';
    if (documentType.startsWith('D')) return 'Permiso de Conducir';
    if (documentType.startsWith('V')) return 'Visa';
    return 'Documento Desconocido';
  }

  Map<String, String> get mrzValidationDetails {
    if (mrz == null) return {'status': 'No disponible'};

    final Map<String, String> details = {};
    details['tipo'] = documentCategory;
    details['estado'] = 'En proceso';

    try {
      final mrzLines = mrz!.split('\n');

      // 1. Validar número de líneas y formato
      if (documentType.startsWith('P')) {
        if (mrzLines.length != 2 || mrzLines.any((line) => line.length != 44)) {
          details['estado'] = 'Inválido';
          details['error'] = 'Formato de pasaporte inválido';
          return details;
        }
      } else {
        if (mrzLines.length != 3 || mrzLines.any((line) => line.length != 30)) {
          details['estado'] = 'Inválido';
          details['error'] = 'Formato de ID inválido';
          return details;
        }
      }

      // 2. Verificar caracteres válidos
      final validChars = RegExp(r'^[A-Z0-9<]+$');
      if (!validChars.hasMatch(mrz!.replaceAll('\n', ''))) {
        details['estado'] = 'Inválido';
        details['error'] = 'Caracteres inválidos detectados';
        return details;
      }

      // 3. Verificar inicio según país
      final countryCode = documentNumber.substring(0, 3).toUpperCase();
      final expectedStart =
          documentType.startsWith('P') ? 'P$countryCode' : 'I<$countryCode';
      if (!mrz!.startsWith(expectedStart)) {
        details['estado'] = 'Inválido';
        details['error'] = 'Inicio del MRZ inválido';
        return details;
      }

      // 4. Verificar fechas
      try {
        final birthDate = DateTime.parse(dateOfBirth);
        final expiryDateObj = DateTime.parse(expiryDate);
        final now = DateTime.now();

        if (birthDate.year < 1900 || birthDate.isAfter(now)) {
          details['error_fecha'] = 'Fecha de nacimiento inválida';
          return details;
        }

        details['fecha_nacimiento_válida'] = '✓';
        details['fecha_expiración_válida'] =
            expiryDateObj.isAfter(now) ? '✓' : '✗';
      } catch (e) {
        details['error_fecha'] = 'Error en formato de fechas';
        return details;
      }

      // 5. Verificar dígitos de control
      if (mrzParsed != null && mrzParsed!['checksums'] != null) {
        final checksums = mrzParsed!['checksums'] as Map<String, dynamic>;
        var allChecksValid = true;

        checksums.forEach((key, value) {
          final checkName = switch (key) {
            'document_number_check' => 'Control documento',
            'date_of_birth_check' => 'Control fecha nac.',
            'expiry_date_check' => 'Control fecha exp.',
            'final_check' => 'Control final',
            _ => key
          };

          details[checkName] = value == true ? '✓' : '✗';
          if (value != true) allChecksValid = false;
        });

        if (!allChecksValid) {
          details['estado'] = 'Checksums inválidos';
          return details;
        }
      }

      // 6. Verificar coherencia de nombres
      if (mrzParsed != null && mrzParsed!['mrz_names'] != null) {
        final mrzNames = (mrzParsed!['mrz_names'] as String).toUpperCase();
        final docNames = '$lastName, $firstName'.toUpperCase();

        if (!mrzNames.contains(docNames.replaceAll(' ', ''))) {
          details['estado'] = 'Nombres no coinciden';
          details['error_nombres'] = 'Los nombres en el MRZ no coinciden';
          return details;
        }
        details['coherencia_nombres'] = '✓';
      }

      // 7. Validaciones específicas por país
      switch (countryCode) {
        case 'BOL':
          final validCI =
              RegExp(r'^\d{7}[0-9A-Z]\d{2}$').hasMatch(documentNumber);
          details['formato_ci_boliviano'] = validCI ? '✓' : '✗';
          if (!validCI) {
            details['error_ci'] = 'Formato CI inválido';
            return details;
          }
          break;

        case 'PER':
          final validDNI = RegExp(r'^\d{8}$').hasMatch(documentNumber);
          details['formato_dni_peruano'] = validDNI ? '✓' : '✗';
          if (!validDNI) {
            details['error_dni'] = 'DNI debe tener 8 dígitos';
            return details;
          }
          break;

        case 'COL':
          final validCC = RegExp(r'^\d{8,10}$').hasMatch(documentNumber);
          details['formato_cc_colombiana'] = validCC ? '✓' : '✗';
          if (!validCC) {
            details['error_cc'] = 'CC debe tener entre 8 y 10 dígitos';
            return details;
          }
          break;
      }

      // Si llegamos aquí, todo está válido
      details['estado'] = 'Válido';
      details['formato'] =
          documentType.startsWith('P') ? 'TD3 (Pasaporte)' : 'TD1 (ID)';
      details['caracteres_válidos'] = '✓';
      details['formato_líneas'] = '✓';
      details['inicio_correcto'] = '✓';
    } catch (e) {
      details['estado'] = 'Error';
      details['error'] = e.toString();
    }
    return details;
  }

  // Removed unused method _validateCountrySpecific - logic moved to mrzValidationDetails
}
