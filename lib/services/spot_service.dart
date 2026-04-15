import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/tourist_spot.dart';
import '../models/spot_rating.dart';

class SpotService {
  SpotService._();
  static final SpotService instance = SpotService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _spots =>
      _db.collection('spots');

  CollectionReference<Map<String, dynamic>> _ratingsOf(String spotId) =>
      _spots.doc(spotId).collection('ratings');

  Stream<List<TouristSpot>> watchSpots() {
    return _spots.orderBy('name').snapshots().map(
          (snap) => snap.docs.map(TouristSpot.fromDoc).toList(),
        );
  }

  Stream<TouristSpot> watchSpot(String spotId) {
    return _spots.doc(spotId).snapshots().map(TouristSpot.fromDoc);
  }

  Stream<List<SpotRating>> watchRatings(String spotId) {
    return _ratingsOf(spotId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(SpotRating.fromDoc).toList());
  }

  Future<void> seedIfEmpty(List<TouristSpot> seed) async {
    final snap = await _spots.limit(1).get();
    if (snap.docs.isNotEmpty) return;
    final batch = _db.batch();
    for (final s in seed) {
      batch.set(_spots.doc(s.id), s.toMap());
    }
    await batch.commit();
  }

  Future<void> addRating({
    required String spotId,
    required int stars,
    required String comment,
    required File image,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Not signed in');

    final ratingRef = _ratingsOf(spotId).doc();
    final imageRef = _storage
        .ref()
        .child('spot_images/$spotId/${ratingRef.id}.jpg');
    await imageRef.putFile(image);
    final imageUrl = await imageRef.getDownloadURL();

    final spotRef = _spots.doc(spotId);
    await _db.runTransaction((tx) async {
      final spotSnap = await tx.get(spotRef);
      final data = spotSnap.data() ?? {};
      final prevCount = (data['ratingCount'] as int?) ?? 0;
      final prevAvg = (data['averageRating'] as num?)?.toDouble() ?? 0;
      final newCount = prevCount + 1;
      final newAvg = ((prevAvg * prevCount) + stars) / newCount;

      tx.set(ratingRef, {
        'userId': user.uid,
        'userEmail': user.email ?? '',
        'stars': stars,
        'comment': comment,
        'imageUrl': imageUrl,
        'createdAt': FieldValue.serverTimestamp(),
      });

      tx.update(spotRef, {
        'averageRating': newAvg,
        'ratingCount': newCount,
        if (data['coverImageUrl'] == null) 'coverImageUrl': imageUrl,
      });
    });
  }
}
