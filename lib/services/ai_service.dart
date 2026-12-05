import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AiService {
  static const _apiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const _model = 'gemini-3.5-flash-lite';
  static const categories = [
    'Pantalon',
    'Short',
    'Haut',
    'Veste',
    'Manteau',
    'Robe',
    'Jupe',
    'Chaussures',
    'Bottes',
    'Baskets',
    'Sac',
    'Accessoire',
  ];

  /// Retourne la catégorie du vêtement, ou 'Autre' en cas d'échec.
  Future<String> detectCategory(Uint8List bytes, String mimeType) async {
    if (_apiKey.isEmpty) {
      debugPrint('GEMINI_API_KEY manquante');
      return 'Autre';
    }
    final url = Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'x-goog-api-key': _apiKey,
        },
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {
                  'inline_data': {
                    'mime_type': mimeType,
                    'data': base64Encode(bytes),
                  }
                },
                {
                  'text': 'Classe le vêtement ou l\'article de cette image dans '
                      'exactement une de ces catégories : '
                      '${categories.join(', ')}. '
                      'Réponds uniquement par le mot de la catégorie.'
                }
              ]
            }
          ]
        }),
      );
      if (response.statusCode != 200) {
        debugPrint('Erreur Gemini ${response.statusCode} : ${response.body}');
        return 'Autre';
      }
      final data = jsonDecode(response.body);
      final text = data['candidates']?[0]?['content']?['parts']?[0]?['text']
          as String?;
      if (text == null) {
        debugPrint('Réponse Gemini vide : ${response.body}');
        return 'Autre';
      }
      debugPrint('Gemini a répondu : $text');
      return categories.firstWhere(
        (c) => text.toLowerCase().contains(c.toLowerCase()),
        orElse: () => 'Autre',
      );
    } catch (e) {
      debugPrint('Erreur IA : $e');
      return 'Autre';
    }
  }
}