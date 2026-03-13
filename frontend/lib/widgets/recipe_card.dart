import 'package:flutter/material.dart';

class RecipeCard extends StatelessWidget {
  final Map<String, dynamic> recipe;
  final VoidCallback onTap;
  final String heroPrefix;

  const RecipeCard({super.key, required this.recipe, required this.onTap, this.heroPrefix = ''});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: Hero(
                tag: 'recipe_image_${heroPrefix}${recipe['_id']}',
                child: Image.network(
                  recipe['image'] ?? 'https://via.placeholder.com/400',
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      Container(height: 150, color: Colors.grey, child: const Icon(Icons.image)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(recipe['title'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.orange, size: 16),
                      Text(' ${recipe['rating']}   '),
                      const Icon(Icons.timer, color: Colors.grey, size: 16),
                      Text(' ${recipe['duration']}dk   '),
                      const Icon(Icons.group, color: Colors.grey, size: 16),
                      Text(' ${recipe['servings']} kişi'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.person, color: Colors.blueGrey, size: 16),
                      Text(
                        recipe['author'] != null ? ' Ekleyen: ${recipe['author']['name']}' : ' Ekleyen: Anonim',
                        style: const TextStyle(color: Colors.blueGrey, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
