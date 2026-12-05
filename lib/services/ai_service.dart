import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

// Remplace par ta nouvelle clé API Gemini
const String geminiApiKey = 'AQ.Ab8RN6JNehTJr2o-jLqIFL0OflwY9QW80hzLbOpdk4MAeffU9Q';

const List<String> categories = [
  'Pantalon',
  'Short',
  'Haut',
  'Veste',
  'Costume',
  'Robe',
  'Chaussures',
  'Accessoire',
];

Future<String> detectCategory(Uint8List bytes, String mimeType) async {
  // Vérification de la clé API
  if (geminiApiKey.isEmpty) {
    debugPrint('IA : la clé Gemini n\'a pas été renseignée');
    return 'Autre';
  }

  // Prompt envoyé à Gemini
  final prompt =
      'Classe le vêtement de cette image dans exactement une catégorie '
      'parmi : ${categories.join(', ')}. '
      'Réponds uniquement par le nom de la catégorie.';

  try {
    // Appel à l'API Gemini
    final res = await http.post(
      Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/'
        'gemini-flash-lite-latest:generateContent?key=$geminiApiKey',
      ),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt},
              {
                'inline_data': {
                  'mime_type': mimeType,
                  'data': base64Encode(bytes),
                },
              },
            ],
          },
        ],
      }),
    );

    // Affichage des informations de réponse
    debugPrint('IA statut : ${res.statusCode}');
    debugPrint('IA réponse : ${res.body}');

    // Vérification du statut HTTP
    if (res.statusCode != 200) {
      debugPrint('IA : erreur lors de la communication avec Gemini');
      return 'Autre';
    }

    // Récupération de la réponse JSON
    final data = jsonDecode(res.body);

    // Vérification de la présence d'une réponse
    if (data['candidates'] == null ||
        data['candidates'].isEmpty ||
        data['candidates'][0]['content'] == null ||
        data['candidates'][0]['content']['parts'] == null ||
        data['candidates'][0]['content']['parts'].isEmpty) {
      debugPrint('IA : aucune catégorie retournée');
      return 'Autre';
    }

    // Extraction de la catégorie
    final text =
        (data['candidates'][0]['content']['parts'][0]['text'] as String)
            .trim()
            .toLowerCase();

    debugPrint('IA catégorie détectée : $text');

    // Comparaison avec les catégories autorisées
    for (final category in categories) {
      if (text.contains(category.toLowerCase())) {
        debugPrint('IA résultat final : $category');
        return category;
      }
    }

    // Catégorie non reconnue
    debugPrint('IA : catégorie non reconnue');
    return 'Autre';
  } catch (e) {
    debugPrint('IA erreur : $e');
    return 'Autre';
  }
}
