import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/api_service.dart';

class AddRecipeScreen extends StatefulWidget {
  final ApiService apiService;
  const AddRecipeScreen({super.key, required this.apiService});

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _ingredientsCtrl = TextEditingController();
  final _stepsCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _servingsCtrl = TextEditingController();
  String _category = 'Ana Yemek';
  bool _isLoading = false;

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final data = {
      'title': _titleCtrl.text,
      'category': _category,
      'ingredients': _ingredientsCtrl.text.split('\n').where((s) => s.trim().isNotEmpty).toList(),
      'steps': _stepsCtrl.text.split('\n').where((s) => s.trim().isNotEmpty).toList(),
      'duration': int.tryParse(_durationCtrl.text) ?? 30,
      'servings': int.tryParse(_servingsCtrl.text) ?? 4,
      'image': 'https://via.placeholder.com/400'
    };

    final success = await widget.apiService.createRecipe(data);
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tarif başarıyla eklendi!')));
      context.pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tarif eklenirken hata oluştu.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yeni Tarif Ekle')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(labelText: 'Tarif Adı'),
              validator: (v) => v!.isEmpty ? 'Boş bırakılamaz' : null,
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: ['Çorba', 'Ana Yemek', 'Ara Sıcak', 'Salata', 'Tatlı'].map((c) {
                return DropdownMenuItem(value: c, child: Text(c));
              }).toList(),
              onChanged: (val) => setState(() => _category = val!),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: TextFormField(
                  controller: _durationCtrl,
                  decoration: const InputDecoration(labelText: 'Süre (dk)'),
                  keyboardType: TextInputType.number,
                )),
                const SizedBox(width: 10),
                Expanded(child: TextFormField(
                  controller: _servingsCtrl,
                  decoration: const InputDecoration(labelText: 'Porsiyon (kişi)'),
                  keyboardType: TextInputType.number,
                )),
              ],
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _ingredientsCtrl,
              decoration: const InputDecoration(labelText: 'Malzemeler (Her satıra bir malzeme)'),
              maxLines: 4,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _stepsCtrl,
              decoration: const InputDecoration(labelText: 'Yapılışı (Her satıra bir adım)'),
              maxLines: 4,
            ),
            const SizedBox(height: 20),
            if (_isLoading) const Center(child: CircularProgressIndicator())
            else ElevatedButton(onPressed: _submit, child: const Text('Tarifi Kaydet'))
          ],
        ),
      ),
    );
  }
}
