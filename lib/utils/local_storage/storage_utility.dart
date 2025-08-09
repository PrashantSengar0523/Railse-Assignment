import 'package:get_storage/get_storage.dart';

class StorageService {
  StorageService._();
  static final StorageService _instance = StorageService._();
  factory StorageService() => _instance;

  final GetStorage _storage = GetStorage();

  Future<void> writeForUser(String key, dynamic value, String deviceId) async {
    await _storage.write("${deviceId}_$key", value);
  }

  dynamic readForUser(String key, String deviceId) {
    return _storage.read("${deviceId}_$key");
  }

  void removeForUser(String key, String deviceId) {
    _storage.remove("${deviceId}_$key");
  }
}
