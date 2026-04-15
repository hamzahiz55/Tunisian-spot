import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

class TouristSpot {
  final String id;
  final String name;
  final String description;
  final double latitude;
  final double longitude;
  final double averageRating;
  final int ratingCount;
  final String? coverImageUrl;

  TouristSpot({
    required this.id,
    required this.name,
    required this.description,
    required this.latitude,
    required this.longitude,
    this.averageRating = 0,
    this.ratingCount = 0,
    this.coverImageUrl,
  });

  LatLng get latLng => LatLng(latitude, longitude);

  factory TouristSpot.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return TouristSpot(
      id: doc.id,
      name: data['name'] as String,
      description: (data['description'] as String?) ?? '',
      latitude: (data['latitude'] as num).toDouble(),
      longitude: (data['longitude'] as num).toDouble(),
      averageRating: (data['averageRating'] as num?)?.toDouble() ?? 0,
      ratingCount: (data['ratingCount'] as int?) ?? 0,
      coverImageUrl: data['coverImageUrl'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'description': description,
        'latitude': latitude,
        'longitude': longitude,
        'averageRating': averageRating,
        'ratingCount': ratingCount,
        'coverImageUrl': coverImageUrl,
      };
}
