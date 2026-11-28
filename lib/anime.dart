class Anime {
  final String id;
  final String name;
  final String desc;
  final String? image;
  final String rating;
  final int? episodeCount;

  const Anime({
    required this.id,
    required this.name,
    required this.desc,
    required this.image,
    required this.rating,
    this.episodeCount,
  });

  factory Anime.fromJson(Map<String, dynamic> data) {
    final attributes = data["attributes"] as Map<String, dynamic>? ?? {};

    // 1. ID
    final id = data["id"]?.toString() ?? "";

    // 2. الاسم الحقيقي canonicalTitle مع fallback لـ slug (A4)
    final canonicalTitle = attributes["canonicalTitle"]?.toString().trim();
    final slug = attributes["slug"]?.toString().trim();
    final name = (canonicalTitle != null && canonicalTitle.isNotEmpty)
        ? canonicalTitle
        : (slug != null && slug.isNotEmpty ? slug : "Unknown");

    // 3. الوصف مع fallback (A1)
    final rawDesc = attributes["description"]?.toString().trim();
    final desc =
        (rawDesc != null && rawDesc.isNotEmpty) ? rawDesc : "No description";

    // 4. الصورة مع حماية إن posterImage نفسها تكون null (A1)
    final posterImage = attributes["posterImage"] as Map<String, dynamic>?;
    final image = posterImage?["medium"]?.toString() ??
        posterImage?["small"]?.toString();

    // 5. التقييم String مع fallback "N/A" (A1)
    final rawRating = attributes["averageRating"]?.toString().trim();
    final rating =
        (rawRating != null && rawRating.isNotEmpty) ? rawRating : "N/A";

    // 6. عدد الحلقات كـ رقم int? (A1)
    final rawEpisodes = attributes["episodeCount"];
    final int? episodeCount = rawEpisodes is int
        ? rawEpisodes
        : int.tryParse(rawEpisodes?.toString() ?? "");

    return Anime(
      id: id,
      name: name,
      desc: desc,
      image: image,
      rating: rating,
      episodeCount: episodeCount,
    );
  }
}