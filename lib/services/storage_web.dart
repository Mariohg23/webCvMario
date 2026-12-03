import 'package:web/web.dart' as web;

class StorageService {
  static String? getItem(String key) => web.window.localStorage.getItem(key);
  static void setItem(String key, String value) =>
      web.window.localStorage.setItem(key, value);
}