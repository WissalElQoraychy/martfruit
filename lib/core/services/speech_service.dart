import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

class SpeechService {
  final SpeechToText _speechToText = SpeechToText();
  bool _isInitialized = false;
  bool _isListening = false;

  // Initialiser le service de reconnaissance vocale
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      print('🎤 Vérification permission microphone...');

      // Demander la permission du microphone
      final status = await Permission.microphone.request();

      print('🎤 Status permission: ${status}');

      if (!status.isGranted) {
        print('❌ Permission microphone refusée');
        if (status.isPermanentlyDenied) {
          print('⚠️ Permission refusée définitivement - Ouvrir les paramètres');
          await openAppSettings();
        }
        return false;
      }

      print('✅ Permission microphone accordée');
      print('🎤 Initialisation Speech-to-Text...');

      // Initialiser Speech-to-Text
      _isInitialized = await _speechToText.initialize(
        onError: (error) {
          print('❌ Erreur Speech: ${error.errorMsg}');
          _isListening = false;
        },
        onStatus: (status) {
          print('📊 Status Speech: $status');
          if (status == 'done' || status == 'notListening') {
            _isListening = false;
          }
        },
      );

      if (_isInitialized) {
        print('✅ Speech-to-Text initialisé avec succès');

        // Afficher les langues disponibles
        final locales = await _speechToText.locales();
        print('🌍 Langues disponibles: ${locales.length}');
        final frLocale = locales.where((l) => l.localeId.startsWith('fr')).toList();
        print('🇫🇷 Langues françaises: ${frLocale.map((l) => l.localeId).join(", ")}');
      } else {
        print('❌ Échec initialisation Speech-to-Text');
      }

      return _isInitialized;
    } catch (e) {
      print('❌ Erreur initialisation Speech: $e');
      return false;
    }
  }

  // Démarrer l'écoute
  Future<void> startListening({
    required Function(String) onResult,
    Function(String)? onError,
  }) async {
    print('🎤 Tentative de démarrage écoute...');

    if (!_isInitialized) {
      print('⚠️ Service non initialisé, initialisation...');
      final initialized = await initialize();
      if (!initialized) {
        final error = 'Service de reconnaissance vocale non initialisé';
        print('❌ $error');
        onError?.call(error);
        return;
      }
    }

    if (_isListening) {
      print('⚠️ Déjà en écoute, arrêt...');
      await stopListening();
    }

    try {
      print('🎤 Démarrage écoute en français...');

      // Vérifier les locales disponibles
      final locales = await _speechToText.locales();
      final frLocale = locales.firstWhere(
            (l) => l.localeId.toLowerCase().startsWith('fr'),
        orElse: () => locales.first,
      );
      print('🇫🇷 Utilisation locale: ${frLocale.localeId}');

      await _speechToText.listen(
        onResult: (result) {
          print('📝 Résultat: "${result.recognizedWords}" (final: ${result.finalResult})');
          if (result.finalResult && result.recognizedWords.isNotEmpty) {
            onResult(result.recognizedWords);
          }
        },
        localeId: frLocale.localeId, // ✅ Utiliser le locale détecté
        listenMode: ListenMode.confirmation,
        cancelOnError: false, // ✅ Ne pas annuler sur erreur
        partialResults: true,
        onSoundLevelChange: (level) {
          // Afficher le niveau sonore pour debug
          if (level > 0) {
            print('🔊 Niveau sonore: $level');
          }
        },
        listenFor: Duration(seconds: 30), // ✅ Écouter plus longtemps
        pauseFor: Duration(seconds: 5), // ✅ Pause avant de s'arrêter
      );

      _isListening = true;
      print('✅ Écoute démarrée avec succès');
    } catch (e) {
      final error = 'Erreur lors du démarrage de l\'écoute: $e';
      print('❌ $error');
      onError?.call(error);
      _isListening = false;
    }
  }

  // Arrêter l'écoute
  Future<void> stopListening() async {
    if (_isListening) {
      print('🛑 Arrêt de l\'écoute...');
      await _speechToText.stop();
      _isListening = false;
      print('✅ Écoute arrêtée');
    }
  }

  // Annuler l'écoute
  Future<void> cancelListening() async {
    if (_isListening) {
      print('❌ Annulation de l\'écoute...');
      await _speechToText.cancel();
      _isListening = false;
      print('✅ Écoute annulée');
    }
  }

  // Vérifier si le service écoute actuellement
  bool get isListening => _isListening;

  // Vérifier si le service est disponible
  bool get isAvailable => _isInitialized && _speechToText.isAvailable;

  // Obtenir les langues disponibles
  Future<List<LocaleName>> getLocales() async {
    if (!_isInitialized) {
      await initialize();
    }
    return _speechToText.locales();
  }

  // Vérifier l'état de la permission
  Future<PermissionStatus> checkPermission() async {
    return await Permission.microphone.status;
  }
}