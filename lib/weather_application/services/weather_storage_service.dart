import 'package:cloud_firestore/cloud_firestore.dart';

class WeatherStorageService {
  WeatherStorageService({
    required this.firestore,
  });

  final FirebaseFirestore firestore;

  Future<void> saveLastCity({
    required String userId,
    required String city,
  }) {
    return firestore.collection('users').doc(userId).set({
      'lastCity': city,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<String?> getLastCity(String userId) async {
    final snapshot = await firestore.collection('users').doc(userId).get();
    final data = snapshot.data();
    if (data == null) {
      return null;
    }

    final value = data['lastCity'];
    return value is String && value.trim().isNotEmpty ? value.trim() : null;
  }
}
