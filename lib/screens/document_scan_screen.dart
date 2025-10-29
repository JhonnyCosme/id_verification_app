import 'dart:io';
import 'package:flutter/material.dart';
import '../widgets/document_scanner_widget.dart';

class DocumentScanScreen extends StatelessWidget {
  const DocumentScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear Documento'),
        backgroundColor: Colors.blue,
      ),
      body: DocumentScannerWidget(
        onDocumentScanned: (path) {
          // Mostrar vista previa del documento escaneado
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              title: const Text('Documento Detectado'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.file(File(path)),
                  const SizedBox(height: 16),
                  const Text('¿Desea usar esta imagen?'),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // Cierra el diálogo
                  },
                  child: const Text('Reintentar'),
                ),
                ElevatedButton(
                  onPressed: () {
                    // Regresar con la ruta de la imagen
                    Navigator.pop(context);
                    Navigator.pop(context, path);
                  },
                  child: const Text('Usar esta imagen'),
                ),
              ],
            ),
          );
        },
        onError: (error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $error'),
              backgroundColor: Colors.red,
            ),
          );
        },
      ),
    );
  }
}
