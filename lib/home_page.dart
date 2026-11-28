import 'package:flutter/material.dart';
import 'package:myanime_1/anime.dart';
import 'package:myanime_1/anime_card.dart';
import 'package:myanime_1/anime_service.dart';
import 'package:myanime_1/api_exception.dart';
import 'package:myanime_1/app_drawer.dart';
import 'package:myanime_1/storage_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  final List<Anime> _animes = [];
  List<String> _favIds = [];

  bool _isInitialLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  String? _initialError;
  String _searchQuery = "";
  bool _onlyUpcoming = false;

  @override
  void initState() {
    super.initState();
    debugPrint("Home: initState"); // مطلوب في Part C
    _favIds = StorageService.getFavouriteIds();
    _loadFirstPage();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // منع تكرار الطلبات أو التحميل بعد نهاية الصفحات (A5)
    if (_isInitialLoading || _isLoadingMore || !_hasMore) return;

    if (_scrollController.position.pixels + 200 >=
        _scrollController.position.maxScrollExtent) {
      _loadNextPage();
    }
  }

  Future<void> _loadFirstPage() async {
    setState(() {
      _isInitialLoading = true;
      _initialError = null;
      _hasMore = true;
    });

    try {
      final page = await AnimeService.getAnimes(
        offset: 0,
        limit: 20,
        searchQuery: _searchQuery,
        status: _onlyUpcoming ? "upcoming" : null,
      );

      if (!mounted) return;
      setState(() {
        _animes
          ..clear()
          ..addAll(page.animes);
        _hasMore = page.hasMore;
        _isInitialLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _initialError = e.message;
        _isInitialLoading = false;
      });
    }
  }

  Future<void> _loadNextPage() async {
    setState(() => _isLoadingMore = true);

    try {
      final page = await AnimeService.getAnimes(
        offset: _animes.length,
        limit: 20,
        searchQuery: _searchQuery,
        status: _onlyUpcoming ? "upcoming" : null,
      );

      if (!mounted) return;
      setState(() {
        _animes.addAll(page.animes);
        _hasMore = page.hasMore;
        _isLoadingMore = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingMore = false);
      // لو الصفحة التانية أو ما بعدها فشلت نعرض الخطأ في SnackBar (A5)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  Future<void> _toggleFavourite(String animeId) async {
    final updated = await StorageService.toggleFavourite(animeId);
    if (!mounted) return;
    setState(() {
      _favIds = updated;
    });
  }

  void _submitSearch(String value) {
    _searchQuery = value.trim();
    _loadFirstPage();
  }

  void _clearSearch() {
    _searchController.clear();
    _searchQuery = "";
    _loadFirstPage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("MyAnime"),
        actions: [
          FilterChip(
            label: const Text("Upcoming"),
            selected: _onlyUpcoming,
            onSelected: (selected) {
              setState(() => _onlyUpcoming = selected);
              _loadFirstPage();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          // شريط البحث (B2)
          Padding(
            padding: const EdgeInsets.all(10),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: _submitSearch,
              onChanged: (val) {
                setState(() {});
                if (val.isEmpty && _searchQuery.isNotEmpty) {
                  _clearSearch();
                }
              },
              decoration: InputDecoration(
                hintText: "Search anime...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isInitialLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_initialError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_initialError!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadFirstPage,
                child: const Text("Retry"),
              ),
            ],
          ),
        ),
      );
    }

    if (_animes.isEmpty) {
      return Center(
        child: Text(
          _searchQuery.isNotEmpty
              ? 'No results for "$_searchQuery"'
              : "No anime found.",
          style: const TextStyle(fontSize: 16),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadFirstPage,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.65,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final anime = _animes[index];
                  return AnimeCard(
                    anime: anime,
                    isFavourite: _favIds.contains(anime.id),
                    onToggleFavourite: () => _toggleFavourite(anime.id),
                  );
                },
                childCount: _animes.length,
              ),
            ),
          ),
          if (_isLoadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
        ],
      ),
    );
  }
}