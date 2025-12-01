// Configuration des clés API
// ⚠️ IMPORTANT : Ne partagez jamais ce fichier publiquement !

class ApiKeys {
  // Clé API Google Gemini
  // Obtenez votre clé sur : https://aistudio.google.com/app/apikey
  static const String geminiApiKey = 'AIzaSyCxO_vJPm5MDYFDK18XuBdbKFtAKOTkNzg';

  // Vérifier si la clé est configurée
  static bool get isGeminiConfigured => geminiApiKey.isNotEmpty;
}