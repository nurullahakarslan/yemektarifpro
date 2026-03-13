import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/home_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/add_recipe_screen.dart';
import '../screens/login_screen.dart';
import '../screens/recipe_detail_screen.dart';
import '../screens/scaffold_with_nav_bar.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';

class AppRouter {
  static GoRouter createRouter(AuthService authService, ApiService apiService) {
    return GoRouter(
      initialLocation: '/tarifler',
      refreshListenable: authService,
      redirect: (context, state) {
        final isLoggedIn = authService.isAuthenticated;
        final isLoginRoute = state.matchedLocation == '/login';

        // Auth Guard logic: Require login for ALL screens
        if (!isLoggedIn && !isLoginRoute) {
          return '/login';
        }

        if (isLoggedIn && isLoginRoute) {
          return '/tarifler';
        }

        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => LoginScreen(authService: authService),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return ScaffoldWithNavBar(navigationShell: navigationShell, authService: authService);
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/tarifler',
                  builder: (context, state) => HomeScreen(apiService: apiService),
                  routes: [
                    GoRoute(
                      path: ':id',
                      builder: (context, state) {
                        final id = state.pathParameters['id']!;
                        return RecipeDetailScreen(id: id, apiService: apiService);
                      },
                    ),
                  ],
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/favoriler',
                  builder: (context, state) => FavoritesScreen(apiService: apiService),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/profil',
                  builder: (context, state) => ProfileScreen(authService: authService),
                  routes: [
                    GoRoute(
                      path: 'ekle',
                      builder: (context, state) => AddRecipeScreen(apiService: apiService),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
