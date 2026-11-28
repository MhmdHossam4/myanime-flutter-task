import 'package:flutter/material.dart';
import 'package:myanime_1/anime.dart';

class AnimeCard extends StatelessWidget {
  final Anime anime;
  final bool isFavourite;
  final VoidCallback onToggleFavourite;

  const AnimeCard({
    super.key,
    required this.anime,
    required this.isFavourite,
    required this.onToggleFavourite,
  });

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return Container(
      width: height / 4,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: Theme.of(context).colorScheme.primary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              // 1. عرض الصورة أو Placeholder لو الصورة null أو بايظة (A1)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: (anime.image != null && anime.image!.isNotEmpty)
                    ? Image.network(
                        anime.image!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: height / 5,
                        errorBuilder: (context, object, trace) =>
                            _buildPlaceholder(height / 5),
                      )
                    : _buildPlaceholder(height / 5),
              ),

              // 2. زرار القلب للمفضلة (B3)
              Positioned(
                top: 6,
                left: 6,
                child: IconButton(
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.9),
                    padding: const EdgeInsets.all(4),
                  ),
                  onPressed: onToggleFavourite,
                  icon: Icon(
                    isFavourite ? Icons.favorite : Icons.favorite_border,
                    color: isFavourite ? Colors.red : Colors.grey.shade700,
                  ),
                ),
              ),

              // 3. التقييم (يعرض "N/A" لو مفيش تقييم) (A1)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: Colors.black87,
                  ),
                  child: Text(
                    anime.rating,
                    style: const TextStyle(
                      color: Colors.amber,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // 4. الاسم الحقيقي (canonicalTitle)
          Text(
            anime.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),

          // 5. عدد الحلقات
          Text(
            anime.episodeCount != null
                ? "Episodes: ${anime.episodeCount}"
                : "Episodes: ?",
            style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
          ),
          const SizedBox(height: 4),

          // 6. الوصف (يعرض "No description" لو فاضي)
          Expanded(
            child: Text(
              anime.desc,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder(double boxHeight) {
    return Container(
      width: double.infinity,
      height: boxHeight,
      color: Colors.grey.shade300,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_not_supported_outlined, size: 36, color: Colors.grey),
          SizedBox(height: 4),
          Text("No Image", style: TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
    );
  }
}