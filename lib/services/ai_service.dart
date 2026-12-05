import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AiService {
  static const _apiKey = String.fromEnvironment('GEMINI_API_KEY');
  static const _models = [
    'gemini-3.5-flash-lite',
    'gemini-flash-latest',
    'gemini-flash-lite-latest',
  ];

  /// Dernière erreur rencontrée (null si tout s'est bien passé).
  String? lastError;

  static const Map<String, List<String>> _keywords = {
    'Bottes': ['botte', 'boot'],
    'Baskets': ['basket', 'sneaker', 'trainer'],
    'Sandales': ['sandale', 'sandal'],
    'Escarpins': ['escarpin', 'heel', 'pump'],
    'Chaussures': ['chaussure', 'shoe', 'mocassin', 'loafer'],
    'Pantalon': ['pantalon', 'jean', 'pant', 'trouser'],
    'Short': ['short'],
    'Veste': ['veste', 'jacket', 'blouson'],
    'Manteau': ['manteau', 'coat'],
    'Robe': ['robe', 'dress'],
    'Jupe': ['jupe', 'skirt'],
    'Haut': ['haut', 'top', 'shirt', 'chemise', 'pull', 'sweat', 'blouse'],
    'Sac': ['sac', 'bag'],
    'Accessoire': ['accessoire', 'accessor'],
  };

  static List<String> get categories => _keywords.keys.toList();

  static String _normalize(String s) {
    const from = 'àâäéèêëîïôöùûüç';
    const to = 'aaaeeeeiioouuuc';
    var out = s.toLowerCase();
    for (var i = 0; i < from.length; i++) {
      out = out.replaceAll(from[i], to[i]);
    }
    return out;
  }

  static String _match(String answer) {
    final text = _normalize(answer).trim();

    // 1. Réponse exacte : le nom de la catégorie lui-même
    for (final category in _keywords.keys) {
      if (text == _normalize(category)) return category;
    }

    // 2. Sinon, mots-clés (les plus longs d'abord pour éviter les faux positifs)
    final entries = <(String, String)>[
      for (final e in _keywords.entries)
        for (final k in e.value) (e.key, k),
    ]..sort((a, b) => b.$2.length.compareTo(a.$2.length));

    for (final (category, keyword) in entries) {
      if (text.contains(keyword)) return category;
    }
    return 'Autre';
  }

  Future<String> detectCategory(Uint8List bytes, String mimeType) async {
    lastError = null;
    if (_apiKey.isEmpty) {
      lastError =
          'Clé API absente : relancez avec --dart-define=GEMINI_API_KEY=...';
      debugPrint(lastError);
      return 'Autre';
    }

    final body = jsonEncode({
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
              'text': 'Classe l\'article de cette image dans exactement '
                  'une de ces catégories : ${categories.join(', ')}. '
                  'Réponds uniquement par le mot de la catégorie.'
            }
          ]
        }
      ]
    });

    for (final model in _models) {
      try {
        final response = await http.post(
          Uri.parse(
              'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent'),
          headers: {
            'Content-Type': 'application/json',
            'x-goog-api-key': _apiKey,
          },
          body: body,
        );
        if (response.statusCode != 200) {
          lastError = 'Gemini ($model) erreur ${response.statusCode}';
          debugPrint('$lastError : ${response.body}');
          continue;
        }
        final data = jsonDecode(response.body);
        final parts = data['candidates']?[0]?['content']?['parts'];
        if (parts is! List || parts.isEmpty) {
          lastError = 'Gemini ($model) a renvoyé une réponse vide';
          debugPrint('$lastError : ${response.body}');
          continue;
        }
        final answer =
            parts.map((p) => (p['text'] ?? '').toString()).join(' ');
        final category = _match(answer);
        debugPrint('Gemini ($model) : "$answer" -> $category');
        if (category == 'Autre') {
          lastError = 'Réponse non reconnue : "$answer"';
        }
        return category;
      } catch (e) {
        lastError = 'Erreur réseau : $e';
        debugPrint(lastError);
      }
    }
    return 'Autre';
  }
}