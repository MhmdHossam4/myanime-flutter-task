import 'package:flutter/material.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/anime_card.dart';
import 'package:myanime_1/anime_service.dart';
import 'package:myanime_1/api_exception.dart';
import 'package:myanime_1/app_drawer.dart';
import 'package:myanime_1/storage_service.dart';

class FavPage extends StatefulWidget {
  const FavPage({super.key});

  @override
  State<FavPage> createState() => _FavPageState();
}

class _FavPageState extends State<FavPage> {
  List<Anime> _favAnimes = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFavourites();
  }

  Future<void> _loadFavourites() async {
    final ids = StorageService.getFavouriteIds();

    if (ids.isEmpty) {
      setState(() {
        _favAnimes = [];
        _isLoading = false;
        _error = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // طلب واحد فقط لكل المفضلات (B3)
      final data = await AnimeService.getFavouritesByIds(ids);
      if (!mounted) return;
      setState(() {
        _favAnimes = data;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    }
  }

  Future<void> _removeFavourite(String animeId) async {
    await StorageService.toggleFavourite(animeId);
    if (!mounted) return;
    setState(() {
      _favAnimes.removeWhere((item) => item.id == animeId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Favourites")),
      drawer: const AppDrawer(),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadFavourites,
              child: const Text("Retry"),
            ),
          ],
        ),
      );
    }

    if (_favAnimes.isEmpty) {
      return const Center(
        child: Text(
          "No favourites yet",
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.65,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: _favAnimes.length,
      itemBuilder: (context, index) {
        final anime = _favAnimes[index];
        return AnimeCard(
          anime: anime,
          isFavourite: true,
          onToggleFavourite: () => _removeFavourite(anime.id),
        );
      },
    );
  }
}