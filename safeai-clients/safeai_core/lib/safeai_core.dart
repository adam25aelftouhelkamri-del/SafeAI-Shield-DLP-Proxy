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
  // TODO 1: change the return type: Future<void> → Future<String?>
  //         (null = success, a String = the error message)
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
      String resultAccess = response.data['accessToken'].substring(0, 20);
      String resultRefresh = response.data['refreshToken'].substring(0, 20);
      print('Access Token (20C): $resultAccess');
      print('Refresh Token (20C): $resultRefresh');
      // save the FULL tokens
      await tokenStorage.saveTokens(
        response.data['accessToken'],
        response.data['refreshToken'],
      );

      // TODO 2: everything worked → return null
      return null;

    } on DioException catch (e) {
      print('Error: ${e.response?.statusCode}');

      // TODO 3: choose the message according to what happened, each case ends with a return
      // - no response at all (e.response == null) → a "can't connect" message
      if(e.response==null){
        return "ERROR:CAN T CONNECT";
      }
      // - status code 400 or 401 → a "wrong username or password" message
      else if(e.response!.statusCode==400 ||e.response!.statusCode==401){
        return "ERROR:WRONG USERNAME OR PASSWORD";
      }else{
        return 'Unexpected problem with  ${e.response!.statusCode}';
      }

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

  // logout = empty the safe. Without tokens, no badge → the server answers 401
  Future<void> logout() async {
    await tokenStorage.clear();
    print('Logged out: tokens deleted');
  }
}