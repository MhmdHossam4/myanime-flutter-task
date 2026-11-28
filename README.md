# MyAnime — Section 6-7 Task

A Flutter anime browsing application built on top of the Kitsu REST API using `dio`, `go_router`, and `shared_preferences`.

## Demo Video
- [Watch Full Demo Video (Login, Favourites, Search, Offline Retry & Multi-Account)](screenshots/demo.mp4)

## Screenshots

| Login | Home | Upcoming |
| :---: | :---: | :---: |
| ![Login](screenshots/login.png) | ![Home](screenshots/home.png) | ![Upcoming](screenshots/upcoming.png) |

| Search (No Results) | Drawer | Favourites |
| :---: | :---: | :---: |
| ![Search](screenshots/search.png) | ![Drawer](screenshots/drawer.png) | ![Favourites](screenshots/favourites.png) |

---

## Part A6: Release Build & Internet Permission

- **What was missing:** The `<uses-permission android:name="android.permission.INTERNET" />` declaration inside `android/app/src/main/AndroidManifest.xml`.
- **Why the debug build worked without it:** Flutter automatically merges `android/app/src/debug/AndroidManifest.xml` during debug builds, which already includes the `INTERNET` permission so Hot Reload and DevTools can communicate with the host machine. Release builds only merge `main/AndroidManifest.xml`, so without explicitly adding the permission there, all network requests fail at runtime.

---

## Part C: Spot the Problem (GoRouter & State Sync)

1. **In Test 1, the heart on Home was updated. Why? What did the console show about the Home page?**
   Using `context.go("/fav")` replaced the active route and disposed `HomePage`. When returning via `context.go("/home")`, Flutter instantiated a brand-new `HomePage` and ran `initState` again (`Home: initState` printed in the console), reloading the updated favourites list from `SharedPreferences`.

2. **In Test 2, the heart on Home is still filled, even though the anime is no longer in favourites. Why? What did the console show this time?**
   Using `context.push("/fav")` pushed `FavouritesPage` on top of `HomePage` in the navigation stack while keeping `HomePage` alive in memory underneath. Calling `context.pop()` simply revealed the existing `HomePage` without rebuilding or calling `initState` again (nothing new was printed in the console), leaving its local `_favIds` state stale.

3. **In Test 2, which screen has the correct favourites, and which screen is showing an old copy?**
   `FavouritesPage` (and `SharedPreferences`) held the accurate, up-to-date favourites, whereas `HomePage` displayed an outdated in-memory copy loaded before navigating away.

4. **How can you fix Test 2 using only what we know so far? What was hard or ugly about it?**
   We can `await context.push("/fav")` in `HomePage`, and once it returns, call `setState(() => _favIds = StorageService.getFavouriteIds())` (or pass an `onChanged` callback to `FavouritesPage`). This is clunky because `HomePage` must manually track navigation return points and re-read storage even when the user made no changes.

5. **Imagine the app grows, and 10 screens show the favourites. Would your fix still work well? Why or why not?**
   No, it would not scale well. Manually wiring callbacks or awaiting navigation across 10 screens introduces tight coupling, duplicated refresh logic, and high risk of stale UI whenever one screen forgets to re-sync—demonstrating why centralized state management is necessary.