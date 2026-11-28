import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static late SharedPreferences _prefs;

  static const String _usersKey = "users_map";
  static const String _currentUserKey = "current_user";

  // بنناديها مرة واحدة في main.dart قبل runApp
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // قراءة كل الحسابات المسجلة
  static Map<String, String> _getUsers() {
    final raw = _prefs.getString(_usersKey);
    if (raw == null) return {};
    return Map<String, String>.from(jsonDecode(raw) as Map);
  }

  // إنشاء حساب جديد (B1)
  static Future<String?> signUp(String username, String password) async {
    final users = _getUsers();
    if (users.containsKey(username)) {
      return "Username already exists";
    }
    users[username] = password;
    await _prefs.setString(_usersKey, jsonEncode(users));
    return null; // تم بنجاح
  }

  // تسجيل الدخول (B1)
  static Future<bool> login(String username, String password) async {
    final users = _getUsers();
    if (users[username] == password) {
      await _prefs.setString(_currentUserKey, username);
      return true;
    }
    return false;
  }

  // تسجيل الخروج (B1)
  static Future<void> logout() async {
    await _prefs.remove(_currentUserKey);
  }

  // معرفة المستخدم الحالي
  static String? get currentUser => _prefs.getString(_currentUserKey);
  static bool get isLoggedIn => currentUser != null;

  // مفتاح المفضلة الخاص بالمستخدم الحالي (B3)
  static String get _favKey => "favs_${currentUser ?? 'guest'}";

  // جلب IDs المفضلة للمستخدم الحالي
  static List<String> getFavouriteIds() {
    return _prefs.getStringList(_favKey) ?? [];
  }

  // إضافة أو حذف أنمي من المفضلة
  static Future<List<String>> toggleFavourite(String animeId) async {
    final favs = getFavouriteIds();
    if (favs.contains(animeId)) {
      favs.remove(animeId);
    } else {
      favs.add(animeId);
    }
    await _prefs.setStringList(_favKey, favs);
    return favs;
  }
}