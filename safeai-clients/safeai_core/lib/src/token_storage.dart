import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// Guarda los tokens de forma cifrada (Keystore en Android, almacén de credenciales en Windows)
class TokenStorage {
  final FlutterSecureStorage storage = FlutterSecureStorage();

  // nombres de las claves donde se guardan los tokens
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';

  Future<void> saveTokens(String accessToken, String refreshToken) async {
    await storage.write(key: accessTokenKey, value: accessToken);
    await storage.write(key: refreshTokenKey, value: refreshToken);
  }

  // devuelve null si no hay ningún token guardado
  Future<String?> getAccessToken() async {
    return storage.read(key: accessTokenKey);
  }

  Future<String?> getRefreshToken() async {
    return storage.read(key: refreshTokenKey);
  }

  // se usa al cerrar sesión
  Future<void> clear() async {
    await storage.delete(key: accessTokenKey);
    await storage.delete(key: refreshTokenKey);
  }
}