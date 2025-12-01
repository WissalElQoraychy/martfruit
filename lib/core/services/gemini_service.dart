import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_keys.dart';

class GeminiService {
  static const String _baseUrl = 'https://generativelanguage.googleapis.com/v1beta';
  // ✅ Modèle stable avec quota gratuit généreux
  static const String _model = 'gemini-2.5-flash';

  // Envoyer un message et obtenir une réponse
  Future<GeminiResponse> sendMessage(String message) async {
    if (!ApiKeys.isGeminiConfigured) {
      throw Exception('Clé API Gemini non configurée');
    }

    try {
      final url = Uri.parse(
        '$_baseUrl/models/$_model:generateContent?key=${ApiKeys.geminiApiKey}',
      );

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': message}
              ]
            }
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates'][0]['content']['parts'][0]['text'];

        return GeminiResponse(
          text: text,
          isSuccess: true,
        );
      } else {
        final errorData = jsonDecode(response.body);
        final errorMessage = errorData['error']['message'] ?? 'Erreur inconnue';

        return GeminiResponse(
          text: '',
          isSuccess: false,
          errorMessage: errorMessage,
        );
      }
    } catch (e) {
      return GeminiResponse(
        text: '',
        isSuccess: false,
        errorMessage: 'Erreur de connexion : $e',
      );
    }
  }

  // Envoyer une conversation complète (historique)
  Future<GeminiResponse> sendConversation(List<ChatMessage> messages) async {
    if (!ApiKeys.isGeminiConfigured) {
      throw Exception('Clé API Gemini non configurée');
    }

    try {
      final url = Uri.parse(
        '$_baseUrl/models/$_model:generateContent?key=${ApiKeys.geminiApiKey}',
      );

      // Convertir les messages en format Gemini
      final contents = messages.map((msg) {
        return {
          'role': msg.isUser ? 'user' : 'model',
          'parts': [
            {'text': msg.text}
          ]
        };
      }).toList();

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': contents,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates'][0]['content']['parts'][0]['text'];

        return GeminiResponse(
          text: text,
          isSuccess: true,
        );
      } else {
        final errorData = jsonDecode(response.body);
        final errorMessage = errorData['error']['message'] ?? 'Erreur inconnue';

        return GeminiResponse(
          text: '',
          isSuccess: false,
          errorMessage: errorMessage,
        );
      }
    } catch (e) {
      return GeminiResponse(
        text: '',
        isSuccess: false,
        errorMessage: 'Erreur de connexion : $e',
      );
    }
  }
}

// Classe pour encapsuler la réponse de Gemini
class GeminiResponse {
  final String text;
  final bool isSuccess;
  final String? errorMessage;

  GeminiResponse({
    required this.text,
    required this.isSuccess,
    this.errorMessage,
  });
}

// Classe pour représenter un message de chat
class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}