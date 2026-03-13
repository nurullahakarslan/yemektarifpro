import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/api_service.dart';
import '../widgets/recipe_card.dart';
import '../widgets/app_drawer.dart';

class HomeScreen extends StatefulWidget {
  final ApiService apiService;
  const HomeScreen({super.key, required this.apiService});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _category;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Tarif ara...',
                  border: InputBorder.none,
                ),
                onChanged: (val) {
                  setState(() => _searchQuery = val);
                },
              )
            : const Text('Yemek Tarifleri'),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                if (_isSearching) {
                  _isSearching = false;
                  _searchController.clear();
                  _searchQuery = '';
                } else {
                  _isSearching = true;
                }
              });
            },
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _catChip('Tümü', null),
                  const SizedBox(width: 8),
                  _catChip('Çorba', 'Çorba'),
                  const SizedBox(width: 8),
                  _catChip('Ara Sıcak', 'Ara Sıcak'),
                  const SizedBox(width: 8),
                  _catChip('Ana Yemek', 'Ana Yemek'),
                  const SizedBox(width: 8),
                  _catChip('Salata', 'Salata'),
                  const SizedBox(width: 8),
                  _catChip('Tatlı', 'Tatlı'),
                ],
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<dynamic>>(
              future: widget.apiService.getRecipes(category: _category, search: _searchQuery),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator()); // Can be shimmer
                }
                if (snapshot.hasError) {
                  return const Center(child: Text('Hata oluştu.'));
                }
                final recipes = snapshot.data ?? [];
                if (recipes.isEmpty) {
                  return const Center(child: Text('Tarif bulunamadı.'));
                }
                return ListView.builder(
                  itemCount: recipes.length,
                  itemBuilder: (context, index) {
                    final r = recipes[index];
                    return RecipeCard(recipe: r, onTap: () {
                      context.push('/tarifler/${r['_id']}');
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _catChip(String label, String? cat) {
    final isSelected = _category == cat;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (val) {
        if(val) setState(() => _category = cat);
      },
    );
  }
}
