import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../widgets/app_drawer.dart';

import 'package:go_router/go_router.dart';

class ProfileScreen extends StatefulWidget {
  final AuthService authService;
  const ProfileScreen({super.key, required this.authService});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isEditing = false;
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;

  @override
  void initState() {
    super.initState();
    final user = widget.authService.currentUser;
    _nameCtrl = TextEditingController(text: user?['name'] ?? '');
    _emailCtrl = TextEditingController(text: user?['email'] ?? '');
  }

  void _saveProfile() async {
    final success = await widget.authService.updateProfile(_nameCtrl.text, _emailCtrl.text);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profil güncellendi')));
      setState(() => _isEditing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.check : Icons.edit),
            onPressed: () {
              if (_isEditing) {
                _saveProfile();
              } else {
                setState(() => _isEditing = true);
              }
            },
          )
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 50,
                child: Icon(Icons.person, size: 50),
              ),
              const SizedBox(height: 16),
              if (_isEditing) ...[
                TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Ad Soyad')),
                TextField(controller: _emailCtrl, decoration: const InputDecoration(labelText: 'E-posta')),
              ] else ...[
                Text(_nameCtrl.text.isEmpty ? 'Misafir' : _nameCtrl.text, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                Text(_emailCtrl.text.isEmpty ? 'E-posta yok' : _emailCtrl.text, style: const TextStyle(fontSize: 16, color: Colors.grey)),
              ],
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.add),
                  onPressed: () => context.push('/profil/ekle'),
                  label: const Text('Yeni Tarif Ekle'),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => widget.authService.logout(),
                  icon: const Icon(Icons.logout),
                  label: const Text('Çıkış Yap'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
