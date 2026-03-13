import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/api_service.dart';
import '../widgets/recipe_card.dart';
import '../widgets/app_drawer.dart';

class FavoritesScreen extends StatefulWidget {
  final ApiService apiService;
  const FavoritesScreen({super.key, required this.apiService});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late Future<List<dynamic>> _futureFavorites;

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  void _loadFavorites() {
    _futureFavorites = widget.apiService.getFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text('Favorilerim')),
      body: FutureBuilder<List<dynamic>>(
        future: _futureFavorites,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Favoriler yüklenirken hata oluştu.'));
          }
          final favorites = snapshot.data ?? [];
          if (favorites.isEmpty) {
            return const Center(child: Text('Favori tarifiniz yok.'));
          }
          return ListView.builder(
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final fav = favorites[index];
              final recipe = fav['recipe'];
              if (recipe == null) return const SizedBox.shrink();
              return Dismissible(
                key: Key(fav['_id']),
                direction: DismissDirection.endToStart,
                onDismissed: (_) async {
                  await widget.apiService.toggleFavorite(recipe['_id'], true);
                  setState(() => _loadFavorites());
                },
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                child: RecipeCard(
                  recipe: recipe, 
                  heroPrefix: 'fav_', 
                  onTap: () {
                    context.push('/tarifler/${recipe['_id']}');
                  }
                ),
              );
            },
          );
        },
      ),
    );
  }
}
