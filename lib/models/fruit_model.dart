import 'dart:io';

class FruitPrediction {
  final String fruitName;
  final double confidence;
  final File image;
  final DateTime timestamp;
  final List<PredictionScore>? topPredictions;

  FruitPrediction({
    required this.fruitName,
    required this.confidence,
    required this.image,
    required this.timestamp,
    this.topPredictions,
  });

  // Obtenir le nom formaté
  String get formattedName {
    return fruitName
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  // Obtenir la confiance formatée
  String get formattedConfidence {
    return '${confidence.toStringAsFixed(1)}%';
  }

  // Niveau de confiance (High, Medium, Low)
  String get confidenceLevel {
    if (confidence >= 80) return 'Élevée';
    if (confidence >= 50) return 'Moyenne';
    return 'Faible';
  }
}

class PredictionScore {
  final String label;
  final double score;

  PredictionScore({
    required this.label,
    required this.score,
  });

  String get formattedLabel {
    return label
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  String get formattedScore {
    return '${score.toStringAsFixed(1)}%';
  }
}