import 'package:dio/dio.dart';
import 'token_storage.dart';

// Interceptor que añade el token JWT a cada petición
// y renueva el token automáticamente cuando el servidor responde 401
class AuthInterceptor extends Interceptor {
  // Dio sin este interceptor: se usa para el refresh y el reintento (evita bucles)
  final Dio plainDio = Dio();
  final TokenStorage storage = TokenStorage();

  // Se ejecuta ANTES de que salga cada petición
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    // el login todavía no tiene token: se deja pasar sin cambios
    if (options.path.contains('/auth/login')) {
      handler.next(options);
      return;
    }

    String? accessToken = await storage.getAccessToken();
    if (accessToken != null) {
      options.headers['Authorization'] = 'Bearer $accessToken';
      print('Token añadido a: ${options.method} ${options.path}');
    }
    // siempre hay que dejar pasar la petición, si no nunca sale
    handler.next(options);
  }

  // Se ejecuta cuando una petición vuelve con ERROR
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // solo se intenta renovar el token si el error es 401
    if (err.response?.statusCode != 401) {
      handler.next(err);
      return;
    }

    // si falla el login o el propio refresh, no se reintenta (evita un bucle infinito)
    if (err.requestOptions.path.contains('/auth/login') ||
        err.requestOptions.path.contains('/auth/refresh')) {
      handler.next(err);
      return;
    }

    String? refreshToken = await storage.getRefreshToken();
    if (refreshToken == null) {
      print('No hay token de refresco: hay que iniciar sesión de nuevo');
      handler.next(err);
      return;
    }

    print('Token caducado: renovando...');

    try {
      // pedir tokens nuevos con el Dio sin interceptor
      final refreshResponse = await plainDio.post(
        'https://dummyjson.com/auth/refresh',
        data: {
          'refreshToken': refreshToken,
          'expiresInMins': 1,
        },
      );

      // guardar los tokens nuevos (el servidor también envía un refresh token nuevo)
      final String newAccessToken = refreshResponse.data['accessToken'];
      final String newRefreshToken = refreshResponse.data['refreshToken'];
      await storage.saveTokens(newAccessToken, newRefreshToken);
      print('Tokens renovados');

      // reenviar la petición que falló, con el token nuevo
      err.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
      final retryResponse = await plainDio.fetch(err.requestOptions);
      print('Reintento: ${err.requestOptions.path} → ${retryResponse.statusCode}');

      // devolver la respuesta correcta, como si no hubiera pasado nada
      handler.resolve(retryResponse);
    } on DioException catch (e) {
      // el refresh o el reintento fallaron: se devuelve el error ORIGINAL
      print('Error al renovar el token: ${e.response?.statusCode}');
      handler.next(err);
    } catch (e) {
      // cualquier otro error inesperado: también se devuelve el original, para que nada se quede colgado
      print('Error inesperado al renovar el token: $e');
      handler.next(err);
    }
  }
}