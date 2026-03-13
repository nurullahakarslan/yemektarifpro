import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.deepOrange),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.person, color: Colors.deepOrange)),
                SizedBox(height: 10),
                Text('TarifApp Pro', style: TextStyle(color: Colors.white, fontSize: 24)),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Ana Sayfa'),
            onTap: () {
              Navigator.pop(context);
              context.go('/tarifler');
            },
          ),
          ListTile(
            leading: const Icon(Icons.favorite),
            title: const Text('Favorilerim'),
            onTap: () {
              Navigator.pop(context);
              context.go('/favoriler');
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Ayarlar'),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ayarlar yapım aşamasında')));
            },
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('Hakkında'),
            onTap: () {
               showAboutDialog(
                context: context,
                applicationName: 'TarifApp Pro',
                applicationVersion: 'v1.0 - BMU1422',
                children: [
                  const Text('Bu uygulama Flutter ve Node.js kullanılarak geliştirilmiştir.')
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
