import 'package:go_router/go_router.dart';
import 'package:myanime_1/storage_service.dart';
import 'fav_page.dart';
import 'home_page.dart';
import 'login_page.dart';

final router = GoRouter(
  initialLocation: "/home",
  redirect: (context, state) {
    final loggedIn = StorageService.isLoggedIn;
    final onLoginPage = state.matchedLocation == "/login";

    if (!loggedIn && !onLoginPage) return "/login";
    if (loggedIn && onLoginPage) return "/home";
    return null;
  },
  routes: [
    GoRoute(path: "/login", builder: (context, state) => const LoginPage()),
    GoRoute(path: "/home", builder: (context, state) => const HomePage()),
    GoRoute(path: "/fav", builder: (context, state) => const FavPage()),
  ],
);