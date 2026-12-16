import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Spring Boot v4.0 백엔드(http://localhost:8080/api/v1) 연동 클라이언트
/// Android 에뮬레이터 실행 시 baseUrl을 'http://10.0.2.2:8080/api/v1'로 전환하세요.
class UeApiClient {
  static final UeApiClient instance = UeApiClient._();

  final Dio dio;

  UeApiClient._()
      : dio = Dio(
          BaseOptions(
            baseUrl: 'http://localhost:8080/api/v1',
            connectTimeout: const Duration(seconds: 5),
            receiveTimeout: const Duration(seconds: 5),
            headers: {'Content-Type': 'application/json'},
          ),
        ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('accessToken');
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  Future<void> saveTokens(String accessToken, String refreshToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('accessToken', accessToken);
    await prefs.setString('refreshToken', refreshToken);
  }

  Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('accessToken');
    await prefs.remove('refreshToken');
  }

  /// v4.0 2-6. 아이디/비밀번호 회원가입 (UNVERIFIED)
  Future<Map<String, dynamic>> register({
    required String loginId,
    required String password,
    required String nickname,
    String? department,
  }) async {
    final res = await dio.post('/auth/register', data: {
      'loginId': loginId,
      'password': password,
      'nickname': nickname,
      'department': department,
    });
    final data = Map<String, dynamic>.from(res.data);
    await saveTokens(data['accessToken'], data['refreshToken']);
    return data;
  }

  /// v4.0 2-7. 아이디/비밀번호 로그인
  Future<Map<String, dynamic>> login({
    required String loginId,
    required String password,
  }) async {
    final res = await dio.post('/auth/login', data: {
      'loginId': loginId,
      'password': password,
    });
    final data = Map<String, dynamic>.from(res.data);
    await saveTokens(data['accessToken'], data['refreshToken']);
    return data;
  }

  /// 2-1. 학교 웹메일 6자리 인증 코드 발송
  Future<Map<String, dynamic>> sendSchoolEmail(String email) async {
    final res = await dio.post('/auth/email/send', data: {'email': email});
    return Map<String, dynamic>.from(res.data);
  }

  /// v4.0 2-8. 대학 웹메일 인증 승격 (UNVERIFIED -> ACTIVE)
  Future<Map<String, dynamic>> verifyUniversity(String email, String code) async {
    final res = await dio.post('/auth/university/verify', data: {
      'email': email,
      'code': code,
    });
    final data = Map<String, dynamic>.from(res.data);
    await saveTokens(data['accessToken'], data['refreshToken']);
    return data;
  }

  /// 12-1. 3단 외부 시세 비교 조회
  Future<Map<String, dynamic>> compareExternalPrice(String query) async {
    final res = await dio.get('/prices/compare', queryParameters: {'query': query});
    return Map<String, dynamic>.from(res.data);
  }

  /// 11-1. 공식/인기 태그 조회
  Future<List<dynamic>> getPopularTags({int limit = 20}) async {
    final res = await dio.get('/tags/popular', queryParameters: {'limit': limit});
    return List<dynamic>.from(res.data);
  }
}
