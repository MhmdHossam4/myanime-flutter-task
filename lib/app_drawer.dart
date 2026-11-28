import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:myanime_1/storage_service.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final user = StorageService.currentUser ?? "Guest";

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(user),
            accountEmail: const Text("MyAnime Account"),
            currentAccountPicture: CircleAvatar(
              child: Text(
                user.isNotEmpty ? user[0].toUpperCase() : "U",
                style: const TextStyle(fontSize: 22),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text("Home"),
            onTap: () {
              Navigator.pop(context);
              context.go("/home");
            },
          ),
          ListTile(
            leading: const Icon(Icons.favorite),
            title: const Text("Favourites"),
            onTap: () {
              Navigator.pop(context);
              context.go("/fav");
            },
          ),
          // لاختبار Test 2 في Part C بسهولة
          ListTile(
            leading: const Icon(Icons.open_in_new),
            title: const Text("Favourites (push - Test 2)"),
            onTap: () {
              Navigator.pop(context);
              context.push("/fav");
            },
          ),
          const Spacer(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Log out", style: TextStyle(color: Colors.red)),
            onTap: () async {
              await StorageService.logout();
              if (context.mounted) {
                context.go("/login");
              }
            },
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
