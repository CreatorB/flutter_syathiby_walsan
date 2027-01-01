import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:rabbaanii_portal/models/user/login.dart';
import 'package:rabbaanii_portal/res/environment_config.dart';
import 'package:rabbaanii_portal/routing/app_router.dart';
import 'package:rabbaanii_portal/utils/logging_interceptor.dart';
import 'package:rabbaanii_portal/utils/remembered_session.dart';
import 'package:rabbaanii_portal/utils/response_interceptor.dart';
import 'package:rabbaanii_portal/utils/rest_exception.dart';
import 'package:rabbaanii_portal/utils/session_guard.dart';
import 'package:rabbaanii_portal/utils/shared_preferences_helper.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'providers.g.dart';

@Riverpod(keepAlive: true)
Logger logger(LoggerRef ref) {
  return Logger();
}

@Riverpod(keepAlive: true)
LoggingInterceptor loggingInterceptor(LoggingInterceptorRef ref) {
  return LoggingInterceptor(ref.watch(loggerProvider));
}

@riverpod
Login? getCurrentUser(GetCurrentUserRef ref) {
  final json = RememberedSession(
    ref.watch(sharedPreferencesHelperProvider),
  ).activeSession();
  if (json == null) return null;
  final currentUser = Login.fromJson(json);
  return currentUser;
}

@Riverpod(keepAlive: true)
Dio sessionProbeDio(SessionProbeDioRef ref) {
  final dio = Dio();
  dio.options.headers['Content-Type'] = 'application/json';
  dio.options.baseUrl = EnvironmentConfig.baseUrl;
  dio.options.connectTimeout = const Duration(seconds: 10);
  dio.options.receiveTimeout = const Duration(seconds: 10);
  dio.options.sendTimeout = const Duration(seconds: 10);
  return dio;
}

@Riverpod(keepAlive: true)
SessionGuard sessionGuard(SessionGuardRef ref) {
  return SessionGuard(
    pref: ref.watch(sharedPreferencesHelperProvider),
    probe: (key) => _periksaKunciSesi(ref, key),
    redirect: () => _arahkanKeLogin(ref),
  );
}

Future<bool> _periksaKunciSesi(SessionGuardRef ref, String key) async {
  final response =
      await ref.read(sessionProbeDioProvider).get<Map<String, dynamic>>(
    'profile/dataaccountwali.php',
    queryParameters: <String, dynamic>{'key': key},
  );
  final body = response.data;
  if (body == null) return true;
  if (RestException.isUnknownSessionMessage(body['msg']?.toString())) {
    return false;
  }
  if (body['errCode']?.toString() == RestException.RESPONSE_USER_NOT_FOUND) {
    return false;
  }
  return true;
}

Future<void> _arahkanKeLogin(SessionGuardRef ref) async {
  try {
    final router = ref.read(goRouterProvider);
    final path = router.routerDelegate.currentConfiguration.uri.path;
    if (path.startsWith('/login')) return;
    router.goNamed(AppRoute.login.name);
  } catch (e) {
    debugPrint('Gagal mengarahkan pengguna ke layar login: $e');
  }
}

@Riverpod(keepAlive: true)
Dio dio(DioRef ref) {
  final dio = Dio();
  dio.interceptors
      .add(ResponseInterceptor(guard: ref.read(sessionGuardProvider)));
  // Add custom error handling interceptor
  // dio.interceptors.add(
  //   InterceptorsWrapper(
  //     onResponse: (response, handler) {
  //       debugPrint('=== RESPONSE ===');
  //       debugPrint('Status: ${response.statusCode}');
  //       debugPrint('Data type: ${response.data.runtimeType}');
  //       debugPrint('Data content: ${response.data}');
        
  //       // Handle String response (HTML/JSON as String)
  //       if (response.data is String) {
  //         final dataString = response.data as String;
  //         debugPrint('Response is String: $dataString');
          
  //         try {
  //           // Try to parse as JSON
  //           final jsonData = jsonDecode(dataString);
            
  //           if (jsonData is Map<String, dynamic>) {
  //             // Cek apakah ini error response
  //             if (jsonData.containsKey('errCode') && 
  //                 jsonData.containsKey('msg') &&
  //                 jsonData['errCode'] != '00') {
  //               final msg = jsonData['msg'] ?? 'Data tidak ditemukan';
  //               debugPrint('⚠️ API Error from JSON String: $msg');
                
  //               // Update response data ke parsed JSON
  //               response.data = jsonData;
                
  //               return handler.reject(
  //                 DioException(
  //                   requestOptions: response.requestOptions,
  //                   response: response,
  //                   type: DioExceptionType.unknown,
  //                   error: msg,
  //                 ),
  //               );
  //             }
              
  //             // Success response, convert to list (retrofit expects List<Pelanggaran>)
  //             response.data = [jsonData];
  //           }
  //         } catch (e) {
  //           debugPrint('Error parsing String response as JSON: $e');
  //         }
          
  //         return handler.next(response);
  //       }
        
  //       // Handle List response dengan error items
  //       if (response.data is List) {
  //         final List<dynamic> dataList = response.data as List<dynamic>;
          
  //         if (dataList.isNotEmpty) {
  //           final firstItem = dataList.first;
            
  //           if (firstItem is Map<String, dynamic>) {
  //             if (firstItem.containsKey('errCode') && 
  //                 firstItem.containsKey('msg') &&
  //                 firstItem['errCode'] != '00') {
  //               final msg = firstItem['msg'] ?? 'Data tidak ditemukan';
  //               debugPrint('⚠️ API Error from List: $msg');
                
  //               return handler.reject(
  //                 DioException(
  //                   requestOptions: response.requestOptions,
  //                   response: response,
  //                   type: DioExceptionType.unknown,
  //                   error: msg,
  //                 ),
  //               );
  //             }
  //           }
  //         }
  //       }
        
  //       return handler.next(response);
  //     },
  //     onError: (error, handler) {
  //       debugPrint('=== DIO ERROR ===');
  //       debugPrint('Error: $error');
  //       debugPrint('Error type: ${error.runtimeType}');
        
  //       if (error.error is String) {
  //         debugPrint('Error message: ${error.error}');
  //       }
        
  //       return handler.next(error);
  //     },
  //   ),
  // );
  // dio.interceptors.add(DebugDioInterceptor());
  // Uncomment berikut untuk log request/response Dio dengan PrettyDioLogger
  dio.interceptors.add(PrettyDioLogger(
    requestBody: true,
    responseBody: true,
    requestHeader: true,
    responseHeader: true,
  ));

  dio.options.headers['Content-Type'] = 'application/json';
  dio.options.baseUrl = EnvironmentConfig.baseUrl;
  return dio;
}

@Riverpod(keepAlive: true)
Dio wordpressDio(WordpressDioRef ref) {
  final dio = Dio();
  dio.interceptors.add(PrettyDioLogger(
    requestBody: false,
    responseBody: false,
    requestHeader: false,
    responseHeader: false,
  ));
  dio.options.headers['Content-Type'] = 'application/json';
  return dio;
}

@Riverpod(keepAlive: true)
FirebaseMessaging firebaseMessaging(FirebaseMessagingRef ref) {
  final fcm = FirebaseMessaging.instance;
  fcm.requestPermission();
  fcm.setForegroundNotificationPresentationOptions(
    alert: true, // Tampilkan heads-up notification
    badge: true,
    sound: true,
  );
  return fcm;
}

@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(SharedPreferencesRef ref) {
  throw UnimplementedError();
}

@Riverpod(keepAlive: true)
SharedPreferencesHelper sharedPreferencesHelper(
  SharedPreferencesHelperRef ref,
) {
  return SharedPreferencesHelper(ref.watch(sharedPreferencesProvider));
}

@riverpod
DateTime? parseDateTime(ParseDateTimeRef ref, String dateString) {
  return DateFormat('yyyy-MM-dd').tryParse(dateString);
}

@riverpod
String? formatTime(FormatTimeRef ref, String? timeString, {String? format}) {
  if (timeString == null) {
    return null;
  }
  try {
    final dateTime = DateFormat('HH:mm:ss').parse(timeString).toLocal();
    return DateFormat(format ?? 'HH:mm').format(dateTime);
  } catch (_) {
    return null;
  }
}

@riverpod
String formatCurrency(FormatCurrencyRef ref, dynamic number) {
  final currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );
  final parseNominal = double.tryParse('$number') ?? 0;
  return currencyFormat.format(parseNominal);
}

@riverpod
String? formatDate(FormatDateRef ref, String dateString, {String? format}) {
  final date = ref.watch(parseDateTimeProvider(dateString));
  if (date == null) return null;
  return DateFormat(format ?? 'dd MMM yyyy', 'id').format(date);
}

@riverpod
String? formatTimeFromDate(FormatTimeFromDateRef ref, String? dateString) {
  if (dateString == null) return null;
  final dateTime = DateTime.tryParse(dateString)?.toLocal();
  if (dateTime == null) return null;
  return DateFormat('HH:mm').format(dateTime);
}

@riverpod
Future<Position> getCurrentLocation(GetCurrentLocationRef ref) async {
  final serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) return Future.error('Location services are disabled.');

  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      return Future.error('Location permissions are denied');
    }
  }

  if (permission == LocationPermission.deniedForever) {
    return Future.error(
        'Location permissions are permanently denied, cannot request permissions.');
  }

  return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high);
}
