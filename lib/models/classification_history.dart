import 'package:cloud_firestore/cloud_firestore.dart';

class ClassificationHistory {
  final String id;
  final String userId;
  final String fruitName;
  final double confidence;
  final String imageUrl; // URL si uploadée, ou path local
  final DateTime timestamp;
  final List<Map<String, dynamic>>? topPredictions;

  ClassificationHistory({
    required this.id,
    required this.userId,
    required this.fruitName,
    required this.confidence,
    required this.imageUrl,
    required this.timestamp,
    this.topPredictions,
  });

  // Créer depuis Firestore
  factory ClassificationHistory.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return ClassificationHistory(
      id: doc.id,
      userId: data['userId'] ?? '',
      fruitName: data['fruitName'] ?? '',
      confidence: (data['confidence'] ?? 0.0).toDouble(),
      imageUrl: data['imageUrl'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      topPredictions: data['topPredictions'] != null
          ? List<Map<String, dynamic>>.from(data['topPredictions'])
          : null,
    );
  }

  // Convertir en Map pour Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'fruitName': fruitName,
      'confidence': confidence,
      'imageUrl': imageUrl,
      'timestamp': Timestamp.fromDate(timestamp),
      'topPredictions': topPredictions,
    };
  }

  // Nom formaté
  String get formattedName {
    return fruitName
        .split('_')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  // Confiance formatée
  String get formattedConfidence {
    return '${confidence.toStringAsFixed(1)}%';
  }

  // Date formatée
  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays == 0) {
      return 'Aujourd\'hui à ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Hier à ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} jours';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }
}