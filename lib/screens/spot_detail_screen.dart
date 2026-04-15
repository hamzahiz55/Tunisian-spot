import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/spot_rating.dart';
import '../models/tourist_spot.dart';
import '../services/spot_service.dart';
import 'add_rating_screen.dart';

class SpotDetailScreen extends StatelessWidget {
  final String spotId;
  const SpotDetailScreen({super.key, required this.spotId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<TouristSpot>(
        stream: SpotService.instance.watchSpot(spotId),
        builder: (context, spotSnap) {
          if (!spotSnap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final spot = spotSnap.data!;
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(spot.name),
                  background: spot.coverImageUrl != null
                      ? CachedNetworkImage(
                          imageUrl: spot.coverImageUrl!,
                          fit: BoxFit.cover,
                        )
                      : Container(color: Colors.teal.shade200),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            spot.ratingCount == 0
                                ? 'No ratings yet'
                                : '${spot.averageRating.toStringAsFixed(1)}  •  ${spot.ratingCount} rating${spot.ratingCount == 1 ? '' : 's'}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(spot.description),
                      const SizedBox(height: 16),
                      const Divider(),
                      Text('Reviews',
                          style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                ),
              ),
              StreamBuilder<List<SpotRating>>(
                stream: SpotService.instance.watchRatings(spotId),
                builder: (context, ratingsSnap) {
                  final ratings = ratingsSnap.data ?? [];
                  if (ratings.isEmpty) {
                    return const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text('Be the first to rate this place.'),
                        ),
                      ),
                    );
                  }
                  return SliverList.builder(
                    itemCount: ratings.length,
                    itemBuilder: (_, i) => _RatingCard(rating: ratings[i]),
                  );
                },
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 96)),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_a_photo),
        label: const Text('Rate with photo'),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => AddRatingScreen(spotId: spotId),
          ),
        ),
      ),
    );
  }
}

class _RatingCard extends StatelessWidget {
  final SpotRating rating;
  const _RatingCard({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: CachedNetworkImage(
              imageUrl: rating.imageUrl,
              fit: BoxFit.cover,
              placeholder: (_, __) =>
                  const Center(child: CircularProgressIndicator()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    for (int i = 0; i < 5; i++)
                      Icon(
                        i < rating.stars ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                        size: 20,
                      ),
                    const Spacer(),
                    Text(
                      DateFormat.yMMMd().format(rating.createdAt),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(rating.userEmail,
                    style: Theme.of(context).textTheme.bodySmall),
                if (rating.comment.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(rating.comment),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
