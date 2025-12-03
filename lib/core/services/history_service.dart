import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/classification_history.dart';

class HistoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'classification_history';

  // Ajouter une classification à l'historique
  Future<void> addClassification({
    required String userId,
    required String fruitName,
    required double confidence,
    required String imageUrl,
    List<Map<String, dynamic>>? topPredictions,
  }) async {
    try {
      await _firestore.collection(_collectionName).add({
        'userId': userId,
        'fruitName': fruitName,
        'confidence': confidence,
        'imageUrl': imageUrl,
        'timestamp': FieldValue.serverTimestamp(),
        'topPredictions': topPredictions,
      });
      print('✅ Classification ajoutée à l\'historique');
    } catch (e) {
      print('❌ Erreur ajout historique: $e');
      rethrow;
    }
  }

  // Obtenir l'historique d'un utilisateur (TRI EN MÉMOIRE - pas besoin d'index)
  Stream<List<ClassificationHistory>> getUserHistory(String userId) {
    return _firestore
        .collection(_collectionName)
        .where('userId', isEqualTo: userId)
    // .orderBy('timestamp', descending: true)  // ← Commenté pour éviter l'index
        .snapshots()
        .map((snapshot) {
      // Récupérer les données
      final histories = snapshot.docs
          .map((doc) => ClassificationHistory.fromFirestore(doc))
          .toList();

      // Trier en mémoire par timestamp décroissant (plus récent en premier)
      histories.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      return histories;
    });
  }

  // Obtenir l'historique avec limite (TRI EN MÉMOIRE)
  Future<List<ClassificationHistory>> getUserHistoryWithLimit(
      String userId,
      int limit,
      ) async {
    try {
      final snapshot = await _firestore
          .collection(_collectionName)
          .where('userId', isEqualTo: userId)
      // .orderBy('timestamp', descending: true)  // ← Commenté
          .get();

      // Trier en mémoire
      final histories = snapshot.docs
          .map((doc) => ClassificationHistory.fromFirestore(doc))
          .toList();

      histories.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      // Limiter après le tri
      return histories.take(limit).toList();
    } catch (e) {
      print('❌ Erreur récupération historique: $e');
      return [];
    }
  }

  // Supprimer une classification
  Future<void> deleteClassification(String classificationId) async {
    try {
      await _firestore.collection(_collectionName).doc(classificationId).delete();
      print('✅ Classification supprimée');
    } catch (e) {
      print('❌ Erreur suppression: $e');
      rethrow;
    }
  }

  // Supprimer tout l'historique d'un utilisateur
  Future<void> clearUserHistory(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_collectionName)
          .where('userId', isEqualTo: userId)
          .get();

      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      print('✅ Historique effacé');
    } catch (e) {
      print('❌ Erreur effacement historique: $e');
      rethrow;
    }
  }

  // Obtenir le nombre total de classifications
  Future<int> getUserClassificationCount(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_collectionName)
          .where('userId', isEqualTo: userId)
          .count()
          .get();

      return snapshot.count ?? 0;
    } catch (e) {
      print('❌ Erreur comptage: $e');
      return 0;
    }
  }

  // Obtenir les statistiques
  Future<Map<String, dynamic>> getUserStats(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_collectionName)
          .where('userId', isEqualTo: userId)
          .get();

      if (snapshot.docs.isEmpty) {
        return {
          'totalClassifications': 0,
          'averageConfidence': 0.0,
          'mostClassified': 'Aucun',
        };
      }

      // Compter les classifications
      final total = snapshot.docs.length;

      // Calculer la confiance moyenne
      double sumConfidence = 0;
      Map<String, int> fruitCounts = {};

      for (var doc in snapshot.docs) {
        final data = doc.data();
        sumConfidence += (data['confidence'] ?? 0.0);

        final fruitName = data['fruitName'] ?? '';
        fruitCounts[fruitName] = (fruitCounts[fruitName] ?? 0) + 1;
      }

      final averageConfidence = sumConfidence / total;

      // Trouver le fruit le plus classifié
      String mostClassified = 'Aucun';
      int maxCount = 0;
      fruitCounts.forEach((fruit, count) {
        if (count > maxCount) {
          maxCount = count;
          mostClassified = fruit;
        }
      });

      return {
        'totalClassifications': total,
        'averageConfidence': averageConfidence,
        'mostClassified': mostClassified,
      };
    } catch (e) {
      print('❌ Erreur stats: $e');
      return {
        'totalClassifications': 0,
        'averageConfidence': 0.0,
        'mostClassified': 'Aucun',
      };
    }
  }
}