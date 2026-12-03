class StorageService {
  static final Map<String, String> _memory = {};
  static String? getItem(String key) => _memory[key];
  static void setItem(String key, String value) => _memory[key] = value;
}