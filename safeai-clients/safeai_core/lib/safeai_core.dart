import 'package:dio/dio.dart';
import 'src/token_storage.dart';
import 'src/auth_interceptor.dart';

export 'src/token_storage.dart';

class AuthService {
  final Dio dio = Dio();
  final TokenStorage tokenStorage = TokenStorage();
  final AuthInterceptor authInterceptor = AuthInterceptor();

  AuthService() {
    dio.interceptors.add(authInterceptor);
  }

  // null = success, a String = the error message to show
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
      print('Status: ${response.statusCode}');
      // never print the full tokens, only the first 20 characters
      String resultAccess = response.data['accessToken'].substring(0, 20);
      String resultRefresh = response.data['refreshToken'].substring(0, 20);
      print('Access Token (20C): $resultAccess');
      print('Refresh Token (20C): $resultRefresh');

      await tokenStorage.saveTokens(
        response.data['accessToken'],
        response.data['refreshToken'],
      );
      return null;
    } on DioException catch (e) {
      print('Error: ${e.response?.statusCode}');
      if (e.response == null) {
        return "ERROR:CAN T CONNECT";
      } else if (e.response!.statusCode == 400 || e.response!.statusCode == 401) {
        return "ERROR:WRONG USERNAME OR PASSWORD";
      } else {
        return 'Unexpected problem with ${e.response!.statusCode}';
      }
    }
  }

  Future<void> getMe() async {
    try {
      final response = await dio.get('https://dummyjson.com/auth/me');
      print('Name: ${response.data['firstName']}');
      print('Status: ${response.statusCode}');
    } on DioException catch (e) {
      print('Error: ${e.response?.statusCode}');
    }
  }

  // US-05 step 3: ask the server who is logged in and return their role
  // null = we couldn't find out → the screen must treat it as "no access"
  Future<String?> getRole() async {
    try {
      // TODO 1: GET 'https://dummyjson.com/auth/me' with dio
      final response = await dio.get('https://dummyjson.com/auth/me');

      // TODO 2: take 'role' from response.data and cast it with as String?
      String? role = response.data['role'] as String?;

      // TODO 3: print the role (not secret, OK to print)
      print("Role: $role");

      // TODO 4: return the role
      return role;
    } on DioException catch (e) {
      // TODO 5: print the error status code (like in getMe)
      print('Error: ${e.response?.statusCode}');
      // TODO 6: return null
      return null;
    }
  }

  // logout = empty the safe. Without tokens, no badge → the server answers 401
  Future<void> logout() async {
    await tokenStorage.clear();
    print('Logged out: tokens deleted');
  }
}