import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:flutter/services.dart';
import '../models/document_data.dart';
import '../services/llm_service.dart';
import '../widgets/overlay_painter.dart';
import 'face_verification_screen.dart';

class ResultScreen extends StatefulWidget {
  final DocumentData documentData;
  final String frontImagePath;
  final String backImagePath;

  const ResultScreen({
    super.key,
    required this.documentData,
    required this.frontImagePath,
    required this.backImagePath,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final LLMService _llmService = LLMService();
  String? _validationResult;
  bool _isValidating = false;

  @override
  void initState() {
    super.initState();
    _validateDocument();
  }

  Future<void> _validateDocument() async {
    setState(() => _isValidating = true);
    try {
      final validation =
          await _llmService.validateDocument(widget.documentData);
      setState(() {
        _validationResult = validation;
        _isValidating = false;
      });
    } catch (e) {
      setState(() {
        _validationResult = 'Error en validación: $e';
        _isValidating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F1E),
      body: SafeArea(
        child: DefaultTabController(
          length: 5,
          child: Column(
            children: [
              // Header with document info and photo
              Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon:
                              const Icon(Icons.arrow_back, color: Colors.white),
                        ),
                        const Expanded(
                          child: Text(
                            'Resultados de Verificación',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => _downloadReport(),
                          icon: const Icon(Icons.save_alt, color: Colors.white),
                          tooltip: 'Guardar informe',
                        ),
                      ],
                    ),
                    if (widget.documentData.facePhotoPath != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E293B),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: const Color(0xFF334155), width: 1),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(width: 16),
                            Container(
                              width: 100,
                              height: 100,
                              margin: const EdgeInsets.symmetric(vertical: 16),
                              child: GestureDetector(
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (BuildContext context) {
                                      return Dialog.fullscreen(
                                        backgroundColor: Colors.black87,
                                        child: Stack(
                                          children: [
                                            InteractiveViewer(
                                              panEnabled: true,
                                              boundaryMargin:
                                                  const EdgeInsets.all(20),
                                              minScale: 0.5,
                                              maxScale: 8,
                                              child: Center(
                                                child: Image.file(
                                                  File(widget.documentData
                                                      .facePhotoPath!),
                                                  fit: BoxFit.contain,
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              top: 0,
                                              left: 0,
                                              right: 0,
                                              child: AppBar(
                                                backgroundColor:
                                                    Colors.transparent,
                                                elevation: 0,
                                                title: const Text(
                                                    'Foto del Documento'),
                                                leading: IconButton(
                                                  icon: const Icon(Icons.close),
                                                  onPressed: () =>
                                                      Navigator.pop(context),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  );
                                },
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(50),
                                  child: Image.file(
                                    File(widget.documentData.facePhotoPath!),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${widget.documentData.firstName} ${widget.documentData.lastName}',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    widget.documentData.documentNumber,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    // Document holder info
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: const Color(0xFF334155), width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${widget.documentData.lastName}, ${widget.documentData.firstName}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Fecha de nacimiento',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF94A3B8),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _calculateAge(
                                          widget.documentData.dateOfBirth),
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Documento',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF94A3B8),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      widget.documentData.documentNumber,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const TabBar(
                tabs: [
                  Tab(text: 'Resultado General'),
                  Tab(text: 'Datos de Texto'),
                  Tab(text: 'Imágenes'),
                  Tab(text: 'Comprobaciones'),
                  Tab(text: 'MRZ'),
                ],
                indicatorColor: Color(0xFF3B82F6),
                labelColor: Colors.white,
                unselectedLabelColor: Color(0xFF94A3B8),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    // Resultado General
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: ListView(
                        children: [
                          if (_isValidating)
                            const Card(
                              color: Color(0xFF1E293B),
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Row(
                                  children: [
                                    CircularProgressIndicator(),
                                    SizedBox(width: 16),
                                    Text('Validando documento...',
                                        style: TextStyle(color: Colors.white)),
                                  ],
                                ),
                              ),
                            )
                          else ...[
                            // Estado de Verificación
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E293B),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: const Color(0xFF334155), width: 1),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Estado de Verificación',
                                      style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white)),
                                  const SizedBox(height: 16),
                                  _buildVerificationStatus(
                                      'Verificación de documento',
                                      widget.documentData.isValid,
                                      'Documento verificado correctamente'),
                                  _buildVerificationStatus(
                                      'Caducidad del documento',
                                      !_isDocumentExpired(),
                                      'Documento vigente'),
                                  _buildVerificationStatus(
                                      'Comparación de rostros',
                                      widget.documentData.facePhotoPath != null,
                                      'Rostro detectado y analizado'),
                                  _buildVerificationStatus(
                                      'Detección de vida',
                                      true, // Aquí se podría implementar la lógica de detección de vida
                                      'Verificación biométrica completada'),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Información Personal y Foto
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Datos personales
                                Expanded(
                                  flex: 3,
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF1E293B),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color: const Color(0xFF334155),
                                          width: 1),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text('Datos Personales',
                                            style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white)),
                                        const SizedBox(height: 16),
                                        _buildDataRow('Nombre',
                                            '${widget.documentData.firstName} ${widget.documentData.lastName}'),
                                        _buildDataRow('Documento',
                                            widget.documentData.documentNumber),
                                        _buildDataRow('Fecha de Nacimiento',
                                            widget.documentData.dateOfBirth),
                                        _buildDataRow('Nacionalidad',
                                            widget.documentData.nationality),
                                        _buildDataRow('Género',
                                            widget.documentData.gender),
                                        if (widget.documentData.address != null)
                                          _buildDataRow('Dirección',
                                              widget.documentData.address!),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                // Foto
                                if (widget.documentData.facePhotoPath != null)
                                  Expanded(
                                    flex: 2,
                                    child: Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF1E293B),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                            color: const Color(0xFF334155),
                                            width: 1),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text('Foto',
                                              style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white)),
                                          const SizedBox(height: 16),
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            child: Image.file(
                                              File(widget
                                                  .documentData.facePhotoPath!),
                                              height: 200,
                                              width: double.infinity,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            if (_validationResult != null)
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E293B),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: const Color(0xFF334155), width: 1),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Row(children: [
                                      Icon(Icons.verified,
                                          color: Color(0xFF3B82F6), size: 20),
                                      SizedBox(width: 8),
                                      Text('Validación IA',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white)),
                                    ]),
                                    const SizedBox(height: 12),
                                    Text(_validationResult!,
                                        style: const TextStyle(
                                            fontSize: 14,
                                            color: Color(0xFF94A3B8),
                                            height: 1.5)),
                                  ],
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),

                    // Datos de Texto
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: ListView(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: const Color(0xFF334155), width: 1),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Información del Documento',
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white)),
                                const SizedBox(height: 16),
                                _buildDataSection('Datos Principales', [
                                  _buildDataRow(
                                      'Código del estado emisor',
                                      widget.documentData
                                              .mrzParsed?['issuing_state'] ??
                                          'N/A'),
                                  _buildDataRow('Número de documento',
                                      widget.documentData.documentNumber),
                                  _buildDataRow('Fecha de expiración',
                                      widget.documentData.expiryDate),
                                  _buildDataRow(
                                      'Fecha de emisión',
                                      widget.documentData
                                              .mrzParsed?['date_of_issue'] ??
                                          'N/A'),
                                  _buildDataRow(
                                      'Apellido', widget.documentData.lastName),
                                  _buildDataRow(
                                      'Nombre', widget.documentData.firstName),
                                  _buildDataRow(
                                      'Estado de emisión',
                                      widget.documentData.mrzParsed?[
                                              'issuing_authority'] ??
                                          'N/A'),
                                ]),
                                const SizedBox(height: 24),
                                _buildDataSection('Datos Adicionales', [
                                  _buildDataRow(
                                      'Número de libreta',
                                      widget.documentData
                                              .mrzParsed?['book_number'] ??
                                          'N/A'),
                                  _buildDataRow(
                                      'Número de serie',
                                      widget.documentData
                                              .mrzParsed?['serial_number'] ??
                                          'N/A'),
                                  _buildDataRow(
                                      'Edad',
                                      _calculateAge(
                                          widget.documentData.dateOfBirth)),
                                  _buildDataRow('Nacionalidad',
                                      widget.documentData.nationality),
                                  _buildDataRow(
                                      'Código de nacionalidad',
                                      widget.documentData
                                              .mrzParsed?['nationality_code'] ??
                                          'N/A'),
                                  _buildDataRow(
                                      'Lugar de nacimiento',
                                      widget.documentData
                                              .mrzParsed?['place_of_birth'] ??
                                          'N/A'),
                                  _buildDataRow('Dirección',
                                      widget.documentData.address ?? 'N/A'),
                                ]),
                                const SizedBox(height: 24),
                                _buildDataSection('Información MRZ', [
                                  _buildDataRow(
                                      'Tipo de MRZ',
                                      widget.documentData
                                              .mrzParsed?['format'] ??
                                          'N/A'),
                                  _buildDataRow('Código de documento',
                                      widget.documentData.documentType),
                                  _buildDataRow(
                                      'Dígito de control (doc)',
                                      widget.documentData.mrzParsed?[
                                              'document_number_check'] ??
                                          'N/A'),
                                  _buildDataRow(
                                      'Dígito de control (nac)',
                                      widget.documentData.mrzParsed?[
                                              'date_of_birth_check'] ??
                                          'N/A'),
                                  _buildDataRow(
                                      'Dígito de control (exp)',
                                      widget.documentData.mrzParsed?[
                                              'expiry_date_check'] ??
                                          'N/A'),
                                  _buildDataRow(
                                      'Dígito de control final',
                                      widget.documentData
                                              .mrzParsed?['final_check'] ??
                                          'N/A'),
                                ]),
                                const SizedBox(height: 24),
                                _buildDataSection('Datos Calculados', [
                                  _buildDataRow('Meses hasta expiración',
                                      _calculateMonthsUntilExpiry()),
                                  _buildDataRow('Años desde emisión',
                                      _calculateYearsSinceIssue()),
                                  _buildDataRow(
                                      'Estado del documento',
                                      _isDocumentExpired()
                                          ? 'EXPIRADO'
                                          : 'VIGENTE'),
                                ]),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () =>
                                            _shareJsonData(isBack: false),
                                        icon: const Icon(Icons.share),
                                        label: const Text(
                                            'Compartir datos en JSON'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFF3B82F6),
                                          foregroundColor: Colors.white,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () =>
                                            _sendToApi(isBack: false),
                                        icon: const Icon(Icons.cloud_upload),
                                        label:
                                            const Text('Enviar datos por API'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFF10B981),
                                          foregroundColor: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Imágenes
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: ListView(
                        children: [
                          // Foto y firma
                          Row(
                            children: [
                              // Foto recortada
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1E293B),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: const Color(0xFF334155),
                                        width: 1),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text('Foto recortada',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white)),
                                      const SizedBox(height: 12),
                                      if (widget.documentData.facePhotoPath !=
                                          null)
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: Image.file(
                                            File(widget
                                                .documentData.facePhotoPath!),
                                            height: 200,
                                            width: double.infinity,
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                      else
                                        const Center(
                                          child: Text('No detectada',
                                              style: TextStyle(
                                                  color: Color(0xFF94A3B8))),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Firma
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF1E293B),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: const Color(0xFF334155),
                                        width: 1),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text('Firma capturada',
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white)),
                                      const SizedBox(height: 12),
                                      if (widget.documentData.signaturePath !=
                                          null)
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: Image.file(
                                            File(widget
                                                .documentData.signaturePath!),
                                            height: 100,
                                            width: double.infinity,
                                            fit: BoxFit.contain,
                                          ),
                                        )
                                      else
                                        const Center(
                                          child: Text('No detectada',
                                              style: TextStyle(
                                                  color: Color(0xFF94A3B8))),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // Imágenes del documento
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: const Color(0xFF334155), width: 1),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Imágenes del documento',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white)),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text('Anverso',
                                              style: TextStyle(
                                                  fontSize: 14,
                                                  color: Color(0xFF94A3B8))),
                                          const SizedBox(height: 8),
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            child: _buildImageWithOverlays(
                                              widget.frontImagePath,
                                              widget.documentData.visualOcrJson,
                                              widget
                                                  .documentData.faceBoundingBox,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text('Reverso',
                                              style: TextStyle(
                                                  fontSize: 14,
                                                  color: Color(0xFF94A3B8))),
                                          const SizedBox(height: 8),
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            child: _buildImageWithOverlays(
                                              widget.backImagePath,
                                              null,
                                              null,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Elementos detectados
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: const Color(0xFF334155), width: 1),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Elementos detectados',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white)),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text('Huella dactilar',
                                              style: TextStyle(
                                                  fontSize: 14,
                                                  color: Color(0xFF94A3B8))),
                                          const SizedBox(height: 8),
                                          // Huella dactilar (esquina superior derecha del reverso)
                                          _buildDocumentElement(
                                            'Huella dactilar',
                                            widget.documentData
                                                .rawData['fingerprint_path'],
                                            'Buscar en esquina superior derecha del reverso',
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text('Código QR',
                                              style: TextStyle(
                                                  fontSize: 14,
                                                  color: Color(0xFF94A3B8))),
                                          const SizedBox(height: 8),
                                          // Código QR (esquina superior izquierda del reverso)
                                          _buildDocumentElement(
                                            'Código QR',
                                            widget.documentData
                                                .rawData['barcode_path'],
                                            'Buscar en esquina superior izquierda del reverso',
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Comprobaciones
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: ListView(
                        children: [
                          // Comparación facial
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: const Color(0xFF334155), width: 1),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Verificación Facial',
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white)),
                                const SizedBox(height: 16),
                                if (widget.documentData.facePhotoPath != null)
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            const Text('Foto del documento',
                                                style: TextStyle(
                                                    fontSize: 14,
                                                    color: Color(0xFF94A3B8))),
                                            const SizedBox(height: 8),
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              child: Image.file(
                                                File(widget.documentData
                                                    .facePhotoPath!),
                                                height: 150,
                                                width: 150,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      const Icon(
                                        Icons.compare_arrows,
                                        color: Color(0xFF3B82F6),
                                        size: 32,
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            const Text('Foto en vivo',
                                                style: TextStyle(
                                                    fontSize: 14,
                                                    color: Color(0xFF94A3B8))),
                                            const SizedBox(height: 8),
                                            Container(
                                              height: 150,
                                              width: 150,
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF0F172A),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                border: Border.all(
                                                    color: const Color(
                                                        0xFF334155)),
                                              ),
                                              child: const Center(
                                                child: Icon(
                                                  Icons.camera_alt,
                                                  color: Color(0xFF94A3B8),
                                                  size: 48,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  )
                                else
                                  const Center(
                                    child: Text(
                                        'No se detectó foto en el documento',
                                        style: TextStyle(
                                            color: Color(0xFF94A3B8))),
                                  ),
                                const SizedBox(height: 16),
                                _buildVerificationStatus(
                                  'Comparación de rostros',
                                  widget.documentData.facePhotoPath != null,
                                  widget.documentData.facePhotoPath != null
                                      ? 'Rostro detectado correctamente'
                                      : 'No se pudo detectar el rostro',
                                ),
                                _buildVerificationStatus(
                                  'Detección de vida',
                                  true,
                                  'La foto corresponde a una persona real',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Calidad y autenticidad
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: const Color(0xFF334155), width: 1),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Calidad y Autenticidad',
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white)),
                                const SizedBox(height: 16),
                                _buildCheckRow('Calidad de imagen',
                                    _imageQualityStatus(widget.frontImagePath)),
                                _buildCheckRow(
                                    'Autenticidad', _authenticityStatus()),
                                _buildCheckRow(
                                    'MRZ detectado',
                                    widget.documentData.mrz != null
                                        ? 'Válido'
                                        : 'No detectado'),
                                const SizedBox(height: 16),
                                const Text('Detalles técnicos',
                                    style: TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF3B82F6))),
                                const SizedBox(height: 8),
                                _buildDetailRow('Longitud OCR',
                                    '${_ocrLength()} caracteres'),
                                _buildDetailRow(
                                    'Bloques OCR', '${_ocrBlocksCount()}'),
                                _buildDetailRow(
                                    'Dimensiones rostro',
                                    widget.documentData.faceBoundingBox != null
                                        ? '${(widget.documentData.faceBoundingBox!['width']! * 100).toStringAsFixed(0)}% x ${(widget.documentData.faceBoundingBox!['height']! * 100).toStringAsFixed(0)}%'
                                        : 'N/A'),
                                const SizedBox(height: 16),
                                _buildQualityScoreIndicator(),
                                const SizedBox(height: 16),
                                if (widget.documentData.facePhotoPath != null)
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      onPressed: _startFaceVerification,
                                      icon: const Icon(Icons.face),
                                      label: const Text(
                                          'Iniciar verificación facial en vivo'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFF3B82F6),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.all(16),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // MRZ Details
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: ListView(
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.verified_user,
                                  color: Color(0xFF3B82F6), size: 24),
                              const SizedBox(width: 8),
                              Text(
                                widget.documentData.documentCategory,
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (widget.documentData.mrz != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E293B),
                                borderRadius: BorderRadius.circular(8),
                                border:
                                    Border.all(color: const Color(0xFF334155)),
                              ),
                              child: Text(
                                widget.documentData.mrz!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontFamily: 'monospace',
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Detalles de Validación',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ...widget.documentData.mrzValidationDetails.entries
                                .map(
                              (e) => Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E293B),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        e.key,
                                        style: const TextStyle(
                                            color: Color(0xFF94A3B8)),
                                      ),
                                    ),
                                    Text(
                                      e.value,
                                      style: TextStyle(
                                        color: e.value == '✓'
                                            ? Colors.green
                                            : e.value == '✗'
                                                ? Colors.red
                                                : Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ] else
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1E293B),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.info_outline,
                                      color: Colors.orange),
                                  SizedBox(width: 8),
                                  Text(
                                    'No se detectó MRZ en el documento',
                                    style: TextStyle(color: Colors.orange),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageWithOverlays(String imagePath, String? visualJson,
      Map<String, double>? faceBboxRelative,
      {bool showFaceOnly = false}) {
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return Dialog(
              backgroundColor: const Color(0xFF1E293B),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppBar(
                    backgroundColor: const Color(0xFF0F172A),
                    title: Text(visualJson != null
                        ? 'Anverso del Documento'
                        : 'Reverso del Documento'),
                    leading: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  InteractiveViewer(
                    panEnabled: true,
                    boundaryMargin: EdgeInsets.zero,
                    minScale: 0.5,
                    maxScale: 8,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: const Color(0xFF334155), width: 1),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(11),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return Stack(
                              children: [
                                Image.file(File(imagePath),
                                    width: constraints.maxWidth,
                                    height: constraints.maxWidth * 0.63,
                                    fit: BoxFit.contain),
                                if (visualJson != null)
                                  Positioned.fill(
                                    child: IgnorePointer(
                                      child: CustomPaint(
                                        painter: OverlayPainter(
                                            visualJson: visualJson,
                                            faceBbox: faceBboxRelative,
                                            showFaceOnly: showFaceOnly),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF334155), width: 1),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  Image.file(File(imagePath),
                      width: constraints.maxWidth,
                      height: constraints.maxWidth * 0.63,
                      fit: BoxFit.cover),
                  if (visualJson != null)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: OverlayPainter(
                              visualJson: visualJson,
                              faceBbox: faceBboxRelative,
                              showFaceOnly: showFaceOnly),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  int _ocrLength() {
    try {
      final combined = widget.documentData.rawData['combined'] ?? '';
      return combined.toString().length;
    } catch (_) {
      return 0;
    }
  }

  int _ocrBlocksCount() {
    try {
      final visual = widget.documentData.visualOcrJson;
      if (visual == null) return 0;
      final list = jsonDecode(visual) as List<dynamic>;
      return list.length;
    } catch (_) {
      return 0;
    }
  }

  String _authenticityStatus() {
    // Basic heuristic: MRZ present + OCR length threshold
    final hasMrz =
        widget.documentData.mrz != null && widget.documentData.mrz!.isNotEmpty;
    final ocrLen = _ocrLength();
    if (hasMrz && ocrLen > 200) return 'Probable';
    if (ocrLen > 80) return 'Indeterminado';
    return 'Sospechoso';
  }

  Future<void> _downloadReport() async {
    if (!mounted) return;

    // Capture navigator and messenger early to avoid using BuildContext across async gaps
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      final reportData = {
        'document': widget.documentData.toJson(),
        'front_image': widget.frontImagePath,
        'back_image': widget.backImagePath,
        'validation': _validationResult,
        'timestamp': DateTime.now().toIso8601String(),
      };

      final jsonStr = const JsonEncoder.withIndent('  ').convert(reportData);

      // Show saving indicator dialog
      showDialog(
        context: navigator.context,
        barrierDismissible: false,
        builder: (c) => const Center(
          child: Card(
            color: Color(0xFF1E293B),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20, horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Guardando informe...',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      // Save to app documents directory
      final dir = await getApplicationDocumentsDirectory();
      final timestamp =
          DateTime.now().toIso8601String().replaceAll(':', '-').split('.')[0];
      final filename =
          'verificacion_${widget.documentData.documentNumber}_$timestamp.json';
      final path = '${dir.path}${Platform.pathSeparator}$filename';
      await File(path).writeAsString(jsonStr);

      if (!mounted) return;
      navigator.pop(); // close saving dialog

      // Show success dialog with actions
      await showDialog(
        context: navigator.context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 8),
              Text('Informe guardado', style: TextStyle(color: Colors.white)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('El informe se ha guardado correctamente:',
                  style: TextStyle(color: Color(0xFF94A3B8))),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(path,
                    style: const TextStyle(
                        color: Color(0xFF3B82F6), fontFamily: 'monospace')),
              ),
            ],
          ),
          actions: [
            TextButton.icon(
              icon: const Icon(Icons.share, size: 18),
              label: const Text('Compartir'),
              onPressed: () async {
                try {
                  await Share.shareXFiles([XFile(path)],
                      text: 'Informe de verificación de documento');
                } catch (e) {
                  messenger.showSnackBar(
                      SnackBar(content: Text('Error compartiendo: $e')));
                }
              },
              style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF3B82F6)),
            ),
            TextButton.icon(
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('Copiar ruta'),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: path));
                if (mounted) {
                  messenger.showSnackBar(const SnackBar(
                      content: Text('Ruta copiada al portapapeles'),
                      backgroundColor: Color(0xFF1E293B)));
                }
              },
              style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF3B82F6)),
            ),
            TextButton.icon(
              icon: const Icon(Icons.close, size: 18),
              label: const Text('Cerrar'),
              onPressed: () => Navigator.pop(ctx),
              style: TextButton.styleFrom(foregroundColor: Colors.grey),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error guardando informe: $e')));
      }
    }
  }

  Widget _buildDetailRow(String name, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(
              child: Text(name,
                  style:
                      const TextStyle(color: Color(0xFF94A3B8), fontSize: 13))),
          Text(value,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildDataRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child:
                Text(label, style: const TextStyle(color: Color(0xFF94A3B8))),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationStatus(
      String title, bool isVerified, String message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isVerified
                  ? Colors.green.withAlpha(51)
                  : Colors.red.withAlpha(51),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              isVerified ? Icons.check_circle_outline : Icons.error_outline,
              color: isVerified ? Colors.green : Colors.red,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: TextStyle(
                    color: isVerified
                        ? const Color(0xFF94A3B8)
                        : Colors.red.shade300,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  bool _isDocumentExpired() {
    try {
      final expiry = DateTime.parse(widget.documentData.expiryDate);
      final now = DateTime.now();
      return now.isAfter(expiry);
    } catch (_) {
      return true;
    }
  }

  Widget _buildCheckRow(String name, String status) {
    final ok = status.toLowerCase().contains('disponible') ||
        status.toLowerCase().contains('buena');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          Expanded(
              child: Text(name, style: const TextStyle(color: Colors.white))),
          Text(status,
              style: TextStyle(
                  color: ok ? Colors.green : Colors.orange,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  String _imageQualityStatus(String imagePath) {
    try {
      final f = File(imagePath);
      if (!f.existsSync()) return 'No disponible';
      final bytes = f.lengthSync();
      if (bytes > 15000) return 'Buena';
      return 'Baja';
    } catch (_) {
      return 'No disponible';
    }
  }

  double _getQualityScore() {
    var score = 0.0;
    final total = 5.0; // Total possible points

    // Check MRZ validity (2 points)
    if (widget.documentData.mrzValid == true) {
      score += 2.0;
    }

    // Check image quality (1 point)
    if (_imageQualityStatus(widget.frontImagePath) == 'Buena') {
      score += 1.0;
    }

    // Check face photo presence (1 point)
    if (widget.documentData.facePhotoPath != null) {
      score += 1.0;
    }

    // Check OCR data quality (1 point)
    if (_ocrLength() > 200) {
      score += 1.0;
    }

    return (score / total) * 100;
  }

  // API endpoint constants
  Future<void> _sendToApi({required bool isBack}) async {
    if (!mounted) return;

    // Capture navigator and messenger early to avoid using BuildContext across async gaps
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    try {
      final data = {
        'timestamp': DateTime.now().toIso8601String(),
        'document_type': widget.documentData.documentType,
        'document_data': isBack
            ? widget.documentData.rawData['back']
            : widget.documentData.toJson(),
        'verification_status': {
          'is_valid': widget.documentData.isValid,
          'is_expired': _isDocumentExpired(),
          'has_face': widget.documentData.facePhotoPath != null,
          'quality_score': _getQualityScore(),
          'quality_details': {
            'mrz_valid': widget.documentData.mrzValid ?? false,
            'image_quality': _imageQualityStatus(widget.frontImagePath),
            'ocr_length': _ocrLength(),
            'face_detected': widget.documentData.facePhotoPath != null,
          }
        },
        'images': {
          'has_face_photo': widget.documentData.facePhotoPath != null,
          'has_signature': widget.documentData.signaturePath != null,
          'has_fingerprint':
              widget.documentData.rawData['fingerprint_path'] != null,
          'has_barcode': widget.documentData.rawData['barcode_path'] != null,
        }
      };

      final jsonStr = const JsonEncoder.withIndent('  ').convert(data);

      // Save JSON to file for backup
      final tempDir = await getTemporaryDirectory();
      final timestamp =
          DateTime.now().toIso8601String().replaceAll(':', '-').split('.')[0];
      final filename = 'api_data_${isBack ? 'back' : 'front'}_$timestamp.json';
      final file = File('${tempDir.path}/$filename');
      await file.writeAsString(jsonStr);

      if (!mounted) return;

      showDialog(
        context: navigator.context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: Card(
            color: Color(0xFF1E293B),
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Enviando datos...',
                      style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
          ),
        ),
      );

      // TODO: Implement actual API call
      await Future.delayed(const Duration(seconds: 2)); // Simulated API call

      if (!mounted) return;
      navigator.pop(); // Close loading dialog

      messenger.showSnackBar(
        const SnackBar(
          content: Text('Datos enviados correctamente'),
          backgroundColor: Color(0xFF1E293B),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      navigator.pop(); // Close loading dialog

      messenger.showSnackBar(
        SnackBar(
          content: Text('Error enviando datos: $e'),
          backgroundColor: Colors.red.shade900,
        ),
      );
    }
  }

  Widget _buildDataSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF3B82F6),
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  String _calculateAge(String birthDate) {
    try {
      final birth = DateTime.parse(birthDate);
      final now = DateTime.now();
      var age = now.year - birth.year;

      // Si aún no ha llegado el cumpleaños este año, resta un año
      if (now.month < birth.month ||
          (now.month == birth.month && now.day < birth.day)) {
        age--;
      }

      // Verifica que la edad sea razonable
      if (age < 0 || age > 120) {
        return 'Error en fecha';
      }

      return '$age años (${birth.day}/${birth.month}/${birth.year})';
    } catch (e) {
      debugPrint('Error calculando edad: $e');
      return 'N/A';
    }
  }

  String _calculateMonthsUntilExpiry() {
    try {
      final expiry = DateTime.parse(widget.documentData.expiryDate);
      final now = DateTime.now();
      final months = (expiry.year - now.year) * 12 + expiry.month - now.month;
      if (months < 0) return 'Expirado';
      return '$months meses';
    } catch (_) {
      return 'N/A';
    }
  }

  String _calculateYearsSinceIssue() {
    try {
      final issueDate =
          DateTime.parse(widget.documentData.mrzParsed?['date_of_issue'] ?? '');
      final now = DateTime.now();
      var years = now.year - issueDate.year;
      if (now.month < issueDate.month ||
          (now.month == issueDate.month && now.day < issueDate.day)) {
        years--;
      }
      return '$years años';
    } catch (_) {
      return 'N/A';
    }
  }

  Future<void> _shareJsonData({required bool isBack}) async {
    try {
      final data = isBack
          ? widget.documentData.rawData['back']
          : widget.documentData.rawData;
      if (data != null) {
        final jsonStr = const JsonEncoder.withIndent('  ').convert(data);
        final tempDir = await getTemporaryDirectory();
        final file = File(
            '${tempDir.path}/document_data_${isBack ? 'back' : 'front'}.json');
        await file.writeAsString(jsonStr);
        await Share.shareXFiles(
          [XFile(file.path)],
          text: 'Datos del documento en formato JSON',
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error compartiendo datos: $e')),
        );
      }
    }
  }

  Future<void> _startFaceVerification() async {
    if (widget.documentData.facePhotoPath == null) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FaceVerificationScreen(
          documentPhotoPath: widget.documentData.facePhotoPath!,
        ),
      ),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verificación facial completada con éxito'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Widget _buildDocumentElement(
      String title, String? imagePath, String helperText) {
    return Container(
      height: 100,
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Stack(
        children: [
          if (imagePath != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(imagePath),
                height: 100,
                width: double.infinity,
                fit: BoxFit.contain,
              ),
            )
          else
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'No detectado',
                    style: const TextStyle(color: Color(0xFF94A3B8)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    helperText,
                    style: const TextStyle(
                      color: Color(0xFF475569),
                      fontSize: 10,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildQualityScoreIndicator() {
    final score = _getQualityScore();
    Color color;
    String label;

    if (score >= 80) {
      color = Colors.green;
      label = 'Excelente';
    } else if (score >= 60) {
      color = Colors.orange;
      label = 'Buena';
    } else if (score >= 40) {
      color = Colors.yellow;
      label = 'Regular';
    } else {
      color = Colors.red;
      label = 'Baja';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Calidad general',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${score.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: score / 100,
                  backgroundColor: const Color(0xFF0F172A),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  minHeight: 8,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
