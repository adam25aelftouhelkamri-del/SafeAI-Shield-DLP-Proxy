import 'package:dio/dio.dart';
import 'src/token_storage.dart';
import 'src/auth_interceptor.dart';

export 'src/token_storage.dart';

class AuthService {
  // 1. create the Dio object
  final Dio dio = Dio();

  // 3. a TokenStorage field
  final TokenStorage tokenStorage = TokenStorage();

  final AuthInterceptor authInterceptor = AuthInterceptor();

  AuthService() {
    dio.interceptors.add(authInterceptor);
  }

  // 2. the login method
  Future<void> login(String username, String password) async {
    try {
      final response = await dio.post(
        'https://dummyjson.com/auth/login',
        data: {
          'username': username,
          'password': password,
          'expiresInMins': 1, // NEW: back to 1 minute, to test the refresh
        },
      );
      print('Status: ${response.statusCode}');
      String resultAccess = response.data['accessToken'].substring(0, 20);
      String resultRefresh = response.data['refreshToken'].substring(0, 20);
      print('Access Token (20C): $resultAccess');
      print('Refresh Token (20C): $resultRefresh');
      // save the FULL tokens
      await tokenStorage.saveTokens(
        response.data['accessToken'],
        response.data['refreshToken'],
      );
    } on DioException catch (e) {
      print('Error: ${e.response?.statusCode}');
    }
  }

  Future<void> getMe() async {
    try {
      final response = await dio.get(
        'https://dummyjson.com/auth/me',
      );
      print('Name: ${response.data['firstName']}');
      print('Status: ${response.statusCode}');
    } on DioException catch (e) {
      print('Error: ${e.response?.statusCode}');
    }
  }

  // NEW: logout = empty the safe. Without tokens, no badge → the server answers 401
  Future<void> logout() async {
    await tokenStorage.clear();
    print('Logged out: tokens deleted');
  }
}