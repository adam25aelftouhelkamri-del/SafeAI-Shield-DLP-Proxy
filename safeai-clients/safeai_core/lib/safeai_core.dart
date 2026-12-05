import 'package:dio/dio.dart';
import 'src/token_storage.dart';
import 'src/auth_interceptor.dart';

export 'src/token_storage.dart';

// Servicio de autenticación compartido por las apps móvil y de escritorio
class AuthService {
  final Dio dio = Dio();
  final TokenStorage tokenStorage = TokenStorage();
  final AuthInterceptor authInterceptor = AuthInterceptor();

  AuthService() {
    dio.interceptors.add(authInterceptor);
  }

  // null = éxito; un String = el mensaje de error que se muestra
  Future<String?> login(String username, String password) async {
    try {
      final response = await dio.post(
        'https://dummyjson.com/auth/login',
        data: {
          'username': username,
          'password': password,
          'expiresInMins': 1,
        },
      );
      print('Estado: ${response.statusCode}');

      // nunca imprimir los tokens completos, solo 20 caracteres
      String accessPreview = response.data['accessToken'].substring(0, 20);
      String refreshPreview = response.data['refreshToken'].substring(0, 20);
      print('Token de acceso (20c): $accessPreview');
      print('Token de refresco (20c): $refreshPreview');

      await tokenStorage.saveTokens(
        response.data['accessToken'],
        response.data['refreshToken'],
      );
      return null;
    } on DioException catch (e) {
      print('Error: ${e.response?.statusCode}');
      if (e.response == null) {
        return 'No se puede conectar con el servidor';
      } else if (e.response!.statusCode == 400 || e.response!.statusCode == 401) {
        return 'Usuario o contraseña incorrectos';
      } else {
        return 'Error inesperado (código ${e.response!.statusCode})';
      }
    }
  }

  // Pide al servidor quién ha iniciado sesión y devuelve su rol.
  // null = no se pudo saber → la pantalla lo trata como "sin acceso"
  Future<String?> getRole() async {
    try {
      final response = await dio.get('https://dummyjson.com/auth/me');
      String? role = response.data['role'] as String?;
      print('Rol: $role');
      return role;
    } on DioException catch (e) {
      print('Error: ${e.response?.statusCode}');
      return null;
    }
  }

  // Cerrar sesión: borra los tokens; sin token, el servidor responde 401
  Future<void> logout() async {
    await tokenStorage.clear();
    print('Sesión cerrada: tokens eliminados');
  }
}