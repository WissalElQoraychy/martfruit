import 'dart:io';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class TFLiteService {
  Interpreter? _interpreter;
  List<String>? _labels;
  bool _isInitialized = false;

  // Configuration du modèle - ✅ CORRECTION ICI
  static const String modelPath = 'assets/models/fruit_vegetable_classifier.tflite';
  static const String labelsPath = 'assets/models/labels.txt';
  static const int inputSize = 224;
  static const int numClasses = 36;

  // Initialiser le modèle
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // ✅ UTILISER modelPath au lieu de 'models/...'
      _interpreter = await Interpreter.fromAsset(modelPath);

      // Charger les labels
      final labelsData = await rootBundle.loadString(labelsPath);
      _labels = labelsData.split('\n').where((label) => label.trim().isNotEmpty).toList();

      _isInitialized = true;
      print('✅ TFLite model initialized successfully');
      print('📊 Number of labels: ${_labels?.length}');
    } catch (e) {
      print('❌ Error initializing TFLite: $e');
      rethrow;
    }
  }

  // Classifier une image
  Future<ClassificationResult?> classifyImage(File imageFile) async {
    if (!_isInitialized || _interpreter == null || _labels == null) {
      throw Exception('Model not initialized. Call initialize() first.');
    }

    try {
      final imageBytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(imageBytes);

      if (image == null) {
        throw Exception('Failed to decode image');
      }

      final resizedImage = img.copyResize(
        image,
        width: inputSize,
        height: inputSize,
      );

      final input = _imageToByteListFloat32(resizedImage);
      final output = List.filled(1 * numClasses, 0.0).reshape([1, numClasses]);

      _interpreter!.run(input, output);

      final predictions = output[0] as List<double>;

      double maxScore = predictions[0];
      int maxIndex = 0;

      for (int i = 1; i < predictions.length; i++) {
        if (predictions[i] > maxScore) {
          maxScore = predictions[i];
          maxIndex = i;
        }
      }

      return ClassificationResult(
        label: _labels![maxIndex],
        confidence: maxScore * 100,
        index: maxIndex,
        allScores: predictions,
      );
    } catch (e) {
      print('❌ Error classifying image: $e');
      return null;
    }
  }

  // Obtenir le top N des prédictions
  Future<List<ClassificationResult>> classifyImageTopN(
      File imageFile,
      int topN,
      ) async {
    if (!_isInitialized || _interpreter == null || _labels == null) {
      throw Exception('Model not initialized. Call initialize() first.');
    }

    try {
      final imageBytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(imageBytes);

      if (image == null) {
        throw Exception('Failed to decode image');
      }

      final resizedImage = img.copyResize(
        image,
        width: inputSize,
        height: inputSize,
      );

      final input = _imageToByteListFloat32(resizedImage);
      final output = List.filled(1 * numClasses, 0.0).reshape([1, numClasses]);

      _interpreter!.run(input, output);

      final predictions = output[0] as List<double>;

      List<MapEntry<int, double>> indexedPredictions = [];
      for (int i = 0; i < predictions.length; i++) {
        indexedPredictions.add(MapEntry(i, predictions[i]));
      }

      indexedPredictions.sort((a, b) => b.value.compareTo(a.value));

      final topResults = indexedPredictions.take(topN).map((entry) {
        return ClassificationResult(
          label: _labels![entry.key],
          confidence: entry.value * 100,
          index: entry.key,
          allScores: predictions,
        );
      }).toList();

      return topResults;
    } catch (e) {
      print('❌ Error classifying image: $e');
      return [];
    }
  }

  // Convertir l'image en format d'entrée du modèle
  List<List<List<List<double>>>> _imageToByteListFloat32(img.Image image) {
    final input = List.generate(
      1,
          (_) => List.generate(
        inputSize,
            (_) => List.generate(
          inputSize,
              (_) => List<double>.filled(3, 0.0),
        ),
      ),
    );

    for (int y = 0; y < inputSize; y++) {
      for (int x = 0; x < inputSize; x++) {
        final pixel = image.getPixel(x, y);

        input[0][y][x][0] = pixel.r / 255.0;
        input[0][y][x][1] = pixel.g / 255.0;
        input[0][y][x][2] = pixel.b / 255.0;
      }
    }

    return input;
  }

  // Libérer les ressources
  void dispose() {
    _interpreter?.close();
    _isInitialized = false;
  }

  // Getters
  bool get isInitialized => _isInitialized;
  List<String>? get labels => _labels;
}

// Classe pour encapsuler le résultat de classification
class ClassificationResult {
  final String label;
  final double confidence;
  final int index;
  final List<double> allScores;

  ClassificationResult({
    required this.label,
    required this.confidence,
    required this.index,
    required this.allScores,
  });

  // Obtenir le nom formaté (première lettre en majuscule, remplacer _ par espace)
  String get formattedLabel {
    return label
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  @override
  String toString() {
    return 'ClassificationResult(label: $label, confidence: ${confidence.toStringAsFixed(2)}%)';
  }
}