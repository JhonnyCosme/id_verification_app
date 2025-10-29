import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/document_data.dart';

class LLMService {
  static const String _endpoint = 'https://llm.blackbox.ai/chat/completions';
  static const String _customerId = 'cus_TIC2O9pD2dChs5';
  static const String _model = 'openrouter/claude-sonnet-4';

  Future<DocumentData> processDocumentText(String ocrText) async {
    try {
      final response = await http
          .post(
            Uri.parse(_endpoint),
            headers: {
              'customerId': _customerId,
              'Content-Type': 'application/json',
              'Authorization': 'Bearer xxx',
            },
            body: jsonEncode({
              'model': _model,
              'messages': [
                {
                  'role': 'system',
                  'content':
                      '''Eres un experto en extracción de datos de documentos de identidad.
Analiza el texto OCR proporcionado y extrae SOLO la información estructurada.

REGLAS ESTRICTAS:
1. Extrae SOLO datos que estén explícitamente presentes en el texto
2. Si un campo no está presente, deja el string vacío ""
3. Formatos de fecha: DD/MM/YYYY o DD-MM-YYYY
4. Números de documento: solo dígitos y letras, sin espacios
5. Nombres: capitalizar correctamente

RESPONDE ÚNICAMENTE CON UN JSON válido con esta estructura exacta:
{
  "document_number": "",
  "first_name": "",
  "last_name": "",
  "date_of_birth": "",
  "expiry_date": "",
  "nationality": "",
  "document_type": "",
  "gender": "",
  "address": ""
}'''
                },
                {
                  'role': 'user',
                  'content':
                      'Texto OCR del documento:\n\n$ocrText\n\nExtrae los datos estructurados en formato JSON.'
                }
              ],
              'temperature': 0.1,
              'max_tokens': 1000,
            }),
          )
          .timeout(const Duration(minutes: 2));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];

        // Limpiar el contenido para extraer solo el JSON
        String cleanedContent = content.trim();
        if (cleanedContent.contains('```json')) {
          cleanedContent =
              cleanedContent.split('```json')[1].split('```')[0].trim();
        } else if (cleanedContent.contains('```')) {
          cleanedContent =
              cleanedContent.split('```')[1].split('```')[0].trim();
        }

        final documentJson = jsonDecode(cleanedContent);
        return DocumentData.fromJson(documentJson);
      } else {
        throw Exception(
            'Error en LLM: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error procesando con LLM: $e');
    }
  }

  Future<String> validateDocument(DocumentData data) async {
    try {
      final response = await http
          .post(
            Uri.parse(_endpoint),
            headers: {
              'customerId': _customerId,
              'Content-Type': 'application/json',
              'Authorization': 'Bearer xxx',
            },
            body: jsonEncode({
              'model': _model,
              'messages': [
                {
                  'role': 'system',
                  'content':
                      '''Eres un experto en validación de documentos de identidad.
Analiza los datos extraídos y proporciona una validación concisa.

Verifica:
1. Formato de números de documento
2. Coherencia de fechas (nacimiento < vencimiento)
3. Completitud de datos críticos
4. Formatos correctos

Responde con un resumen de 2-3 líneas sobre la validez del documento.'''
                },
                {
                  'role': 'user',
                  'content':
                      'Datos del documento:\n${jsonEncode(data.toJson())}\n\nValida estos datos.'
                }
              ],
              'temperature': 0.3,
              'max_tokens': 200,
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        return responseData['choices'][0]['message']['content'];
      } else {
        return 'No se pudo validar el documento';
      }
    } catch (e) {
      return 'Error en validación: $e';
    }
  }
}
