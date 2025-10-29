# ID Verification App

Aplicación móvil Flutter para verificación de documentos de identidad con detección de MRZ y verificación facial.

## Características

- 📷 Captura manual de documentos con guías visuales
- 🔍 Detección y recorte automático de documentos
- 📝 Extracción y validación de MRZ (Machine Readable Zone)
- 👤 Detección y extracción de foto del documento
- 📊 Visualización detallada de resultados
- 💾 Exportación de informes en JSON
- 🔄 Verificación facial en vivo (comparación con foto del documento)

## Requisitos

- Flutter >=3.0.0
- Cámara en el dispositivo
- Permisos de cámara y almacenamiento

## Instalación

1. Clona el repositorio:
```bash
git clone https://github.com/JhonnyCosme/id_verification_app.git
```

2. Instala las dependencias:
```bash
flutter pub get
```

3. Ejecuta la aplicación:
```bash
flutter run
```

## Estructura del Proyecto

```
lib/
├── main.dart
├── models/
│   └── document_data.dart
├── screens/
│   ├── camera_screen.dart
│   ├── document_scan_screen.dart
│   ├── face_verification_screen.dart
│   ├── home_screen.dart
│   └── result_screen.dart
├── services/
│   ├── camera_service.dart
│   ├── document_detector_service.dart
│   ├── llm_service.dart
│   ├── mrz_validator.dart
│   └── ocr_service.dart
└── widgets/
	├── document_scanner_widget.dart
	└── overlay_painter.dart
```

## Uso

1. Abre la aplicación
2. Presiona "Escanear Documento"
3. Alinea el documento usando las guías
4. Presiona el botón de captura
5. Confirma o repite la captura
6. Revisa los resultados y validaciones
7. Opcional: realiza verificación facial
8. Exporta o comparte el informe

## Tests

```bash
flutter test
```

## Licencia

Este proyecto está bajo la Licencia MIT.
