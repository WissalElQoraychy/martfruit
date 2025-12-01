import 'package:flutter_tts/flutter_tts.dart';
import 'dart:io' show Platform;

class TTSService {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;
  bool _isSpeaking = false;

  // Getter pour savoir si le TTS est en train de parler
  bool get isSpeaking => _isSpeaking;

  // Initialiser le service TTS avec voix française
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      print('🔊 Initialisation TTS...');

      // Configuration de base
      await _flutterTts.setLanguage('fr-FR');
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);

      // Configuration spécifique par plateforme
      if (Platform.isAndroid) {
        await _configureAndroid();
      } else if (Platform.isIOS) {
        await _configureIOS();
      }

      _isInitialized = true;
      print('✅ TTS initialisé en français');
    } catch (e) {
      print('❌ Erreur initialisation TTS: $e');
    }
  }

  // Configuration Android
  Future<void> _configureAndroid() async {
    try {
      // Lister les voix disponibles
      final voices = await _flutterTts.getVoices;
      print('📱 Voix Android disponibles:');

      // Chercher une voix française
      var frenchVoice;
      for (var voice in voices) {
        final locale = voice['locale']?.toString().toLowerCase() ?? '';
        final name = voice['name']?.toString().toLowerCase() ?? '';

        print('  - ${voice['name']} (${voice['locale']})');

        // Priorité: voix réseau française
        if (locale.startsWith('fr') && name.contains('network')) {
          frenchVoice = voice;
          break;
        }
        // Sinon: n'importe quelle voix française
        if (locale.startsWith('fr') && frenchVoice == null) {
          frenchVoice = voice;
        }
      }

      if (frenchVoice != null) {
        print('✅ Utilisation voix: ${frenchVoice['name']}');
        await _flutterTts.setVoice({
          "name": frenchVoice['name'],
          "locale": frenchVoice['locale']
        });
      } else {
        print('⚠️ Aucune voix française trouvée !');
        print('📥 Les voix françaises doivent être installées.');
        print('Allez dans : Paramètres → Langue → Synthèse vocale → Installer français');
        // Lancer l'installation des données TTS
        await _flutterTts.getEngines;
      }

    } catch (e) {
      print('⚠️ Erreur config Android: $e');
    }
  }

  // Configuration iOS
  Future<void> _configureIOS() async {
    try {
      final voices = await _flutterTts.getVoices;
      print('🍎 Voix iOS disponibles:');

      var frenchVoice;
      for (var voice in voices) {
        final locale = voice['locale']?.toString().toLowerCase() ?? '';
        final name = voice['name']?.toString().toLowerCase() ?? '';

        print('  - ${voice['name']} (${voice['locale']})');

        // Chercher voix française de qualité
        if (locale.startsWith('fr')) {
          // Priorité aux voix "enhanced" ou "premium"
          if (name.contains('thomas') || name.contains('amelie') ||
              name.contains('enhanced') || name.contains('premium')) {
            frenchVoice = voice;
            break;
          }
          if (frenchVoice == null) {
            frenchVoice = voice;
          }
        }
      }

      if (frenchVoice != null) {
        print('✅ Utilisation voix: ${frenchVoice['name']}');
        await _flutterTts.setVoice({
          "name": frenchVoice['name'],
          "locale": frenchVoice['locale']
        });
      }

      // Options iOS
      await _flutterTts.setSharedInstance(true);
    } catch (e) {
      print('⚠️ Erreur config iOS: $e');
    }
  }

  // Lire un texte en français
  Future<void> speak(String text) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      // Nettoyer le texte avant de le lire
      String cleanText = _cleanTextForSpeech(text);

      print('🔊 Préparation TTS: "$cleanText"');

      // Arrêter toute lecture en cours
      await _flutterTts.stop();

      // Forcer la langue française
      await _flutterTts.setLanguage('fr-FR');

      // Callbacks pour debug
      _flutterTts.setStartHandler(() {
        print('▶️ TTS démarré');
        _isSpeaking = true;
      });

      _flutterTts.setCompletionHandler(() {
        print('✅ TTS terminé');
        _isSpeaking = false;
      });

      _flutterTts.setCancelHandler(() {
        print('🛑 TTS annulé');
        _isSpeaking = false;
      });

      _flutterTts.setErrorHandler((msg) {
        print('❌ Erreur TTS: $msg');
        _isSpeaking = false;
        if (msg.contains('-8') || msg.contains('NOT_INSTALLED')) {
          print('');
          print('🚨 ERREUR : Voix française non installée !');
          print('📥 Pour installer :');
          print('   1. Ouvrez les Paramètres Android');
          print('   2. Système → Langue et saisie');
          print('   3. Synthèse vocale → ⚙️ Google');
          print('   4. Installer les données vocales → Français');
          print('');
        }
      });

      // Lire le texte nettoyé
      final result = await _flutterTts.speak(cleanText);
      print('🔊 Speak result: $result');

      if (result == 0) {
        print('⚠️ Échec de la lecture TTS');
      }
    } catch (e) {
      print('❌ Erreur TTS speak: $e');
    }
  }

  // Nettoyer le texte pour la synthèse vocale
  String _cleanTextForSpeech(String text) {
    String cleaned = text;

    // Supprimer TOUS les émojis (plage Unicode complète)
    cleaned = cleaned.replaceAll(RegExp(
        r'[\u{1F300}-\u{1F9FF}]|[\u{2600}-\u{26FF}]|[\u{2700}-\u{27BF}]|[\u{1F000}-\u{1F02F}]|[\u{1F0A0}-\u{1F0FF}]|[\u{1F100}-\u{1F64F}]|[\u{1F680}-\u{1F6FF}]|[\u{1F900}-\u{1F9FF}]|[\u{1FA00}-\u{1FA6F}]|[\u{1FA70}-\u{1FAFF}]|[\u{2300}-\u{23FF}]|[\u{2B50}]|[\u{2B55}]|[\u{231A}-\u{231B}]|[\u{23E9}-\u{23EC}]|[\u{25AA}-\u{25AB}]|[\u{25B6}]|[\u{25C0}]|[\u{25FB}-\u{25FE}]|[\u{2934}-\u{2935}]|[\u{2B05}-\u{2B07}]|[\u{2B1B}-\u{2B1C}]|[\u{3030}]|[\u{303D}]|[\u{3297}]|[\u{3299}]',
        unicode: true
    ), '');

    // Supprimer le formatage Markdown
    cleaned = cleaned.replaceAll('**', '');  // Gras
    cleaned = cleaned.replaceAll('*', '');   // Italique
    cleaned = cleaned.replaceAll('__', '');  // Souligné
    cleaned = cleaned.replaceAll('_', '');   // Italique alt
    cleaned = cleaned.replaceAll('~~', '');  // Barré
    cleaned = cleaned.replaceAll('#', '');   // Titres

    // Supprimer les liens [texte](url) → garder juste le texte
    cleaned = cleaned.replaceAllMapped(
      RegExp(r'\[([^\]]+)\]\([^\)]+\)'),
          (match) => match.group(1) ?? '',
    );

    // Supprimer les listes à puces (garder le contenu)
    cleaned = cleaned.replaceAll(RegExp(r'^\s*[-•+➤►▸▹▪▫⦿⦾]\s', multiLine: true), '');
    cleaned = cleaned.replaceAll(RegExp(r'^\s*\d+\.\s', multiLine: true), '');

    // Supprimer les blocs de code
    cleaned = cleaned.replaceAll(RegExp(r'```[\s\S]*?```'), '');
    cleaned = cleaned.replaceAll(RegExp(r'`[^`]+`'), '');

    // Supprimer les symboles spéciaux inutiles
    cleaned = cleaned.replaceAll(RegExp(r'[→←↑↓↔↕⇒⇐⇑⇓⇔⇕➔➜➝➞➟➠➡➢➣➤]'), '');
    cleaned = cleaned.replaceAll(RegExp(r'[★☆✓✔✕✖✗✘×]'), '');

    // Nettoyer les espaces multiples
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ');

    // Supprimer les sauts de ligne multiples
    cleaned = cleaned.replaceAll(RegExp(r'\n{3,}'), '. ');
    cleaned = cleaned.replaceAll('\n', '. ');

    // Trim
    cleaned = cleaned.trim();

    return cleaned;
  }

  // Arrêter la lecture
  Future<void> stop() async {
    if (_isSpeaking) {
      print('🛑 Arrêt du TTS...');
      await _flutterTts.stop();
      _isSpeaking = false;
      print('✅ TTS arrêté');
    }
  }

  // Mettre en pause
  Future<void> pause() async {
    if (_isSpeaking) {
      print('⏸️ Pause du TTS...');
      await _flutterTts.pause();
      print('✅ TTS en pause');
    }
  }

  // Arrêter immédiatement (avant d'envoyer un nouveau message)
  Future<void> stopImmediately() async {
    print('⚡ Arrêt immédiat du TTS...');
    await _flutterTts.stop();
    _isSpeaking = false;
  }

  // Changer la langue
  Future<void> setLanguage(String language) async {
    await _flutterTts.setLanguage(language);
  }

  // Changer la vitesse (0.0 à 1.0)
  Future<void> setSpeechRate(double rate) async {
    await _flutterTts.setSpeechRate(rate);
  }

  // Changer le volume (0.0 à 1.0)
  Future<void> setVolume(double volume) async {
    await _flutterTts.setVolume(volume);
  }

  // Obtenir les langues disponibles
  Future<List<dynamic>> getLanguages() async {
    return await _flutterTts.getLanguages;
  }

  // Obtenir les voix disponibles
  Future<List<dynamic>> getVoices() async {
    return await _flutterTts.getVoices;
  }

  // Lister toutes les voix disponibles (pour debug)
  Future<void> listAvailableVoices() async {
    try {
      final voices = await _flutterTts.getVoices;
      print('\n=== 🎤 VOIX DISPONIBLES ===');

      final frenchVoices = voices.where((v) {
        final locale = v['locale']?.toString().toLowerCase() ?? '';
        return locale.startsWith('fr');
      }).toList();

      print('\n🇫🇷 Voix françaises (${frenchVoices.length}):');
      for (var voice in frenchVoices) {
        print('  ✓ ${voice['name']} - ${voice['locale']}');
      }

      print('\n🌍 Toutes les voix (${voices.length}):');
      for (var voice in voices) {
        print('  - ${voice['name']} - ${voice['locale']}');
      }
      print('========================\n');
    } catch (e) {
      print('❌ Erreur listage voix: $e');
    }
  }

  // Tester la configuration
  Future<void> testFrenchVoice() async {
    print('\n🧪 Test de la voix française...');
    await initialize();
    await listAvailableVoices();
    await speak('Bonjour, ceci est un test de la voix française.');
  }
}