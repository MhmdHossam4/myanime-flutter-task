import 'package:dio/dio.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/api_client.dart';
import 'package:myanime_1/api_exception.dart';

class AnimePage {
  final List<Anime> animes;
  final bool hasMore;

  const AnimePage({required this.animes, required this.hasMore});
}

class AnimeService {
  // بنستخدم الـ Dio الواحد من ApiClient (A3)
  static final Dio _dio = ApiClient().dio;

  // الحقول اللي الشاشة بتعرضها فقط (A4)
  static const String _fields =
      "canonicalTitle,slug,description,posterImage,averageRating,episodeCount";

  static Future<AnimePage> getAnimes({
    int offset = 0,
    int limit = 20,
    String? searchQuery,
    String? status,
  }) async {
    try {
      final Map<String, dynamic> params = {
        "page[limit]": limit,
        "page[offset]": offset,
        "fields[anime]": _fields,
      };

      // لو في بحث نضيف filter[text] (B2)
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        params["filter[text]"] = searchQuery.trim();
      }

      // لو بنجرب upcoming نضيف filter[status] (A1)
      if (status != null && status.isNotEmpty) {
        params["filter[status]"] = status;
      }

      final response = await _dio.get("/anime", queryParameters: params);

      final responseMap = response.data as Map<String, dynamic>;
      final dataList = responseMap["data"] as List<dynamic>? ?? [];
      final links = responseMap["links"] as Map<String, dynamic>? ?? {};

      // لو links["next"] موجودة يبقى لسه في صفحات تانية (A5)
      final bool hasMore = links["next"] != null;

      // حماية: أنمي واحد بايظ ميوقعش الصفحة كلها (A1)
      final List<Anime> animes = [];
      for (var item in dataList) {
        try {
          if (item is Map<String, dynamic>) {
            animes.add(Anime.fromJson(item));
          }
        } catch (_) {
          // تجاهل العنصر التالف فقط
        }
      }

      return AnimePage(animes: animes, hasMore: hasMore);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw const ApiException("Failed to read data from the server.");
    }
  }

  // جلب كل المفضلات في Request واحد فقط باستخدام filter[id] (B3)
  static Future<List<Anime>> getFavouritesByIds(List<String> ids) async {
    if (ids.isEmpty) return [];

    try {
      final response = await _dio.get(
        "/anime",
        queryParameters: {
          "filter[id]": ids.join(","),
          "page[limit]": 20,
          "fields[anime]": _fields,
        },
      );

      final responseMap = response.data as Map<String, dynamic>;
      final dataList = responseMap["data"] as List<dynamic>? ?? [];

      final List<Anime> animes = [];
      for (var item in dataList) {
        try {
          if (item is Map<String, dynamic>) {
            animes.add(Anime.fromJson(item));
          }
        } catch (_) {}
      }
      return animes;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    } catch (e) {
      throw const ApiException("Failed to load favourites from the server.");
    }
  }
}