import 'package:flutter/material.dart';
import '../services/api_service.dart';

class RecipeDetailScreen extends StatefulWidget {
  final String id;
  final ApiService apiService;

  const RecipeDetailScreen({super.key, required this.id, required this.apiService});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late Future<Map<String, dynamic>> _futureRecipe;
  bool isFavorite = false;

  @override
  void initState() {
    super.initState();
    _futureRecipe = widget.apiService.getRecipeDetail(widget.id);
    _checkFavorite();
  }

  void _checkFavorite() async {
    try {
      final favs = await widget.apiService.getFavorites();
      if (mounted) {
        setState(() {
          isFavorite = favs.any((f) => f['recipe'] != null && f['recipe']['_id'] == widget.id);
        });
      }
    } catch (_) {}
  }

  void _toggleFavorite() async {
    final success = await widget.apiService.toggleFavorite(widget.id, isFavorite);
    if (success && mounted) {
      setState(() {
        isFavorite = !isFavorite;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isFavorite ? 'Favorilere eklendi' : 'Favorilerden çıkarıldı')),
      );
    }
  }

  void _showBottomSheet(BuildContext context, Map<String, dynamic> recipe) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Hızlı Bakış', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text('Kategori: ${recipe['category']}'),
              Text('Puan: ⭐ ${recipe['rating']}'),
              Text('Hazırlama vaktiniz varsa mutlaka deneyin!'),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tarif Detay')),
      floatingActionButton: FloatingActionButton(
        onPressed: _toggleFavorite,
        child: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.red),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _futureRecipe,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Tarif yüklenirken hata oluştu.'));
          }
          final recipe = snapshot.data!;
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => _showBottomSheet(context, recipe),
                  child: Hero(
                    tag: 'recipe_image_${recipe['_id']}',
                    child: Image.network(
                      recipe['image'] ?? 'https://via.placeholder.com/400',
                      width: double.infinity,
                      height: 250,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Container(height: 250, color: Colors.grey, child: const Icon(Icons.image, size: 50)),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(recipe['title'], style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                      Row(
                        children: [
                          const Icon(Icons.timer, color: Colors.grey),
                          Text(' ${recipe['duration']} dk   '),
                          const Icon(Icons.group, color: Colors.grey),
                          Text(' ${recipe['servings']} kişi'),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.person, color: Colors.blueGrey),
                          Text(
                            recipe['author'] != null ? ' Ekleyen: ${recipe['author']['name']}' : ' Ekleyen: Anonim',
                            style: const TextStyle(color: Colors.blueGrey, fontSize: 16),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Text('Malzemeler', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      ...(recipe['ingredients'] as List).map((i) => Text('• $i')),
                      const SizedBox(height: 20),
                      const Text('Yapılışı', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      ...(recipe['steps'] as List).asMap().entries.map((e) => Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Text('${e.key + 1}. ${e.value}'),
                      )),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
