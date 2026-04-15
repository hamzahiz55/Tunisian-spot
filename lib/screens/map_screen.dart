import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../data/seed_spots.dart';
import '../models/tourist_spot.dart';
import '../services/auth_service.dart';
import '../services/spot_service.dart';
import 'spot_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const LatLng _tunisiaCenter = LatLng(34.0, 9.5);
  static bool _seeded = false;

  @override
  void initState() {
    super.initState();
    if (!_seeded) {
      _seeded = true;
      SpotService.instance.seedIfEmpty(seedSpots);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tunisia Spots'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () => AuthService.instance.signOut(),
          ),
        ],
      ),
      body: StreamBuilder<List<TouristSpot>>(
        stream: SpotService.instance.watchSpots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final spots = snapshot.data ?? [];
          return FlutterMap(
            options: const MapOptions(
              initialCenter: _tunisiaCenter,
              initialZoom: 6.5,
              minZoom: 5,
              maxZoom: 18,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.tunisia_spots',
              ),
              MarkerLayer(
                markers: [
                  for (final spot in spots)
                    Marker(
                      point: spot.latLng,
                      width: 44,
                      height: 44,
                      child: _SpotPin(
                        spot: spot,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => SpotDetailScreen(spotId: spot.id),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const _OsmAttribution(),
            ],
          );
        },
      ),
    );
  }
}

class _SpotPin extends StatelessWidget {
  final TouristSpot spot;
  final VoidCallback onTap;

  const _SpotPin({required this.spot, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Tooltip(
        message: '${spot.name}\n${spot.averageRating.toStringAsFixed(1)}★ (${spot.ratingCount})',
        child: const Icon(Icons.location_on, size: 40, color: Colors.redAccent),
      ),
    );
  }
}

class _OsmAttribution extends StatelessWidget {
  const _OsmAttribution();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: EdgeInsets.all(4),
        child: ColoredBox(
          color: Color(0xCCFFFFFF),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            child: Text(
              '© OpenStreetMap contributors',
              style: TextStyle(fontSize: 10),
            ),
          ),
        ),
      ),
    );
  }
}
