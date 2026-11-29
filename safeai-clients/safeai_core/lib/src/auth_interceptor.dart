  import 'package:dio/dio.dart';
  import 'token_storage.dart';

  class AuthInterceptor extends Interceptor {
    // NEW: a plain Dio, WITHOUT this interceptor, used for refresh and retry
    final Dio plainDio = Dio();

    // 1. a TokenStorage field, to read the token
    TokenStorage storage = TokenStorage();

    // 2. this runs automatically BEFORE every request leaves
    @override
    void onRequest(RequestOptions options,
        RequestInterceptorHandler handler) async {
      // 3. if this is the login request → pass it on unchanged, and stop here
      if (options.path.contains("/auth/login")) {
        handler.next(options);
        return;
      }

      // 4. read the access token from storage
      String? accessToken = await storage.getAccessToken();
      String method = options.method;
      String path = options.path;

      // 5. if there is one → add the header  Authorization: Bearer <token>
      if (accessToken != null) {
        options.headers['Authorization'] = 'Bearer $accessToken';
        // 6. print which request got the badge (for testing)
        print("Badge added to: $method  $path");
      }
      // 7. ALWAYS pass the request on, or it never leaves
      handler.next(options);
    }

    // NEW: runs automatically when a request comes back with an ERROR
    @override
    void onError(DioException err, ErrorInterceptorHandler handler) async {
      // 1. if it's NOT a 401 → pass the error on, and stop
      if (err.response?.statusCode != 401) {
        print('Not a 401 → passing the error on');
        handler.next(err);
        return;
      }
      // 2. if the failing request was login or refresh → pass the error on, and stop
      //    (otherwise: possible infinite loop)
      if (err.requestOptions.path.contains("/auth/login") ||
          err.requestOptions.path.contains("/auth/refresh")) {
        print('Login/refresh failed → no retry');
        handler.next(err);
        return;
      }


      // 3. read the refresh token; if it's null → pass the error on, and stop
      String? refreshToken = await storage.getRefreshToken();
      if (refreshToken == null) {
        print('refresh token null');
        handler.next(err);
        return;
      }


      // 4. print that the token expired and you're refreshing
      print("TOKEN EXPIRED");
      print("REFRESHING...");


        try {
  // 5. ask for new tokens, with the plain Dio (no interceptor → no loop)
          final refreshResponse = await plainDio.post(
            'https://dummyjson.com/auth/refresh',
            data: {
              'refreshToken': refreshToken,
              'expiresInMins': 1,
            },
          );

  // 6. save the NEW tokens (the server also sends a new refresh token)
          final String newAccessToken = refreshResponse.data['accessToken'];
          final String newRefreshToken = refreshResponse.data['refreshToken'];
          await storage.saveTokens(newAccessToken, newRefreshToken);
          print('Tokens refreshed');

  // 7. put the new badge on the request that failed
          err.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';

  // 8. resend that same request
          final retryResponse = await plainDio.fetch(err.requestOptions);
          print(
              'Retry: ${err.requestOptions.path} → ${retryResponse.statusCode}');

  // 9. give the successful answer back, as if nothing went wrong
          handler.resolve(retryResponse);
        } on DioException catch (e) {
  // 10. the refresh (or the retry) failed → give up, pass the ORIGINAL error on
          print('Refresh failed: ${e.response?.statusCode}');
          handler.next(err);
        } catch (e) {
  // any other unexpected error → also pass the original error on, so nothing hangs
          print('Unexpected error during refresh: $e');
          handler.next(err);
        }
      }
    }
