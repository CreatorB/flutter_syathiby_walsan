import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rabbaanii_portal/res/strings.dart';
import 'package:rabbaanii_portal/utils/response_interceptor.dart';
import 'package:rabbaanii_portal/utils/rest_exception.dart';
import 'package:rabbaanii_portal/utils/session_guard.dart';
import 'package:rabbaanii_portal/utils/shared_preferences_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.body);

  final Map<String, dynamic> body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const String _kunciSesi = 'aaaaaaaabbbbbbbbccccccccdddddddd';

SharedPreferencesHelper _helper(SharedPreferences prefs) =>
    SharedPreferencesHelper(prefs);

Future<SharedPreferences> _prefs(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('sesi yang tidak dikenal server dibuang seluruhnya', () async {
    final prefs = await _prefs(<String, Object>{
      AppConstant.keyLoginSession: jsonEncode(<String, dynamic>{
        'key': _kunciSesi,
        'user': '08123456789',
      }),
      AppConstant.keyRememberedSession: jsonEncode(<String, dynamic>{
        'key': _kunciSesi,
        'user': '08123456789',
      }),
      AppConstant.keyRememberMe: 'true',
      AppConstant.keySavedPhone: '08123456789',
    });
    final guard = SessionGuard(
      pref: _helper(prefs),
      probe: (key) async => false,
      redirect: () async {},
    );

    final pulih = await guard.restoreSession();

    expect(pulih, isFalse);
    expect(prefs.getString(AppConstant.keyLoginSession), isNull);
    expect(prefs.getString(AppConstant.keyRememberedSession), isNull);
    expect(prefs.getString(AppConstant.keyRememberMe), isNull);
    expect(prefs.getString(AppConstant.keySavedPhone), isNull);
  });

  test('sesi yang masih valid dipakai dan login_session tidak basi', () async {
    final prefs = await _prefs(<String, Object>{
      AppConstant.keyRememberedSession: jsonEncode(<String, dynamic>{
        'key': _kunciSesi,
        'user': '08123456789',
      }),
      AppConstant.keyRememberMe: 'true',
      AppConstant.keySavedPhone: '08123456789',
    });
    final guard = SessionGuard(
      pref: _helper(prefs),
      probe: (key) async => true,
      redirect: () async {},
    );

    final pulih = await guard.restoreSession();

    expect(pulih, isTrue);
    expect(prefs.getString(AppConstant.keyLoginSession), contains(_kunciSesi));
    expect(prefs.getString(AppConstant.keyRememberedSession), isNotNull);
    expect(prefs.getString(AppConstant.keyRememberMe), 'true');
  });

  test('login_session basi diganti sesi yang diingat yang masih valid',
      () async {
    final prefs = await _prefs(<String, Object>{
      AppConstant.keyLoginSession: jsonEncode(<String, dynamic>{
        'key': 'kunci-lama',
        'user': '08123456789',
      }),
      AppConstant.keyRememberedSession: jsonEncode(<String, dynamic>{
        'key': _kunciSesi,
        'user': '08123456789',
      }),
      AppConstant.keyRememberMe: 'true',
      AppConstant.keySavedPhone: '08123456789',
    });
    final guard = SessionGuard(
      pref: _helper(prefs),
      probe: (key) async => key == _kunciSesi,
      redirect: () async {},
    );

    final pulih = await guard.restoreSession();

    expect(pulih, isTrue);
    final sesiAktif = prefs.getString(AppConstant.keyLoginSession);
    expect(sesiAktif, contains(_kunciSesi));
    expect(sesiAktif, isNot(contains('kunci-lama')));
    expect(prefs.getString(AppConstant.keyRememberedSession), isNotNull);
  });

  test('pesan User Not Found dibaca tanpa regard ke huruf besar-kecil',
      () async {
    expect(
      RestException.isUnknownSessionMessage('user not found'),
      isTrue,
    );
    expect(
      RestException.isUnknownSessionMessage('USER NOT FOUND'),
      isTrue,
    );
    expect(
      RestException.isUnknownSessionMessage('Kata sandi salah'),
      isFalse,
    );
    expect(RestException.isUnknownSessionMessage(null), isFalse);
  });

  test('kata sandi salah bukan sesi tidak valid', () async {
    final prefs = await _prefs(<String, Object>{
      AppConstant.keyLoginSession: jsonEncode(<String, dynamic>{
        'key': _kunciSesi,
        'user': '08123456789',
      }),
    });
    final dio = Dio();
    dio.interceptors.add(ResponseInterceptor(
      guard: SessionGuard(
        pref: _helper(prefs),
        probe: (key) async => true,
        redirect: () async {},
      ),
    ));
    dio.httpClientAdapter = _FakeAdapter(<String, dynamic>{
      'status': 'false',
      'errCode': '02',
      'msg': 'Kata sandi salah',
    });

    Object? galat;
    try {
      await dio.get<Map<String, dynamic>>('profile/loginwali.php');
    } catch (e) {
      galat = e;
    }

    expect(galat, isA<DioException>());
    expect(
        (galat! as DioException).error, isNot(isA<SessionExpiredException>()));
    expect(prefs.getString(AppConstant.keyLoginSession), isNotNull);
  });

  test('sukses tanpa data diizardi server bukan sesi tidak valid', () async {
    final prefs = await _prefs(<String, Object>{
      AppConstant.keyLoginSession: jsonEncode(<String, dynamic>{
        'key': _kunciSesi,
        'user': '08123456789',
      }),
    });
    final dio = Dio();
    dio.interceptors.add(ResponseInterceptor(
      guard: SessionGuard(
        pref: _helper(prefs),
        probe: (key) async => true,
        redirect: () async {},
      ),
    ));
    dio.httpClientAdapter = _FakeAdapter(<String, dynamic>{
      'status': 'true',
      'errCode': '01',
      'msg': 'Success',
    });

    Object? galat;
    try {
      await dio.get<Map<String, dynamic>>('settings/datasiswa.php');
    } catch (e) {
      galat = e;
    }

    expect(galat, isNull);
    expect(prefs.getString(AppConstant.keyLoginSession), isNotNull);
  });

  test('sukses tanpa data dengan kunci yang tak dikenal dibuang', () async {
    final prefs = await _prefs(<String, Object>{
      AppConstant.keyLoginSession: jsonEncode(<String, dynamic>{
        'key': _kunciSesi,
        'user': '08123456789',
      }),
    });
    var dibersihkan = false;
    final dio = Dio();
    dio.interceptors.add(ResponseInterceptor(
      guard: SessionGuard(
        pref: _helper(prefs),
        probe: (key) async => false,
        redirect: () async {
          dibersihkan = true;
        },
      ),
    ));
    dio.httpClientAdapter = _FakeAdapter(<String, dynamic>{
      'status': 'true',
      'errCode': '01',
      'msg': 'Success',
    });

    Object? galat;
    try {
      await dio.get<Map<String, dynamic>>('settings/datasiswa.php');
    } catch (e) {
      galat = e;
    }

    expect(galat, isA<DioException>());
    expect((galat! as DioException).error, isA<SessionExpiredException>());
    expect(dibersihkan, isTrue);
    expect(prefs.getString(AppConstant.keyLoginSession), isNull);
  });

  test(
      'pesan User Not Found dengan errCode sukses di.throw sebagai sesi tidak valid',
      () async {
    final prefs = await _prefs(<String, Object>{
      AppConstant.keyLoginSession: jsonEncode(<String, dynamic>{
        'key': _kunciSesi,
        'user': '08123456789',
      }),
    });
    final dio = Dio();
    dio.interceptors.add(ResponseInterceptor(
      guard: SessionGuard(
        pref: _helper(prefs),
        probe: (key) async => true,
        redirect: () async {},
      ),
    ));
    dio.httpClientAdapter = _FakeAdapter(<String, dynamic>{
      'status': 'true',
      'errCode': '01',
      'msg': 'User Not Found',
    });

    Object? galat;
    try {
      await dio.get<Map<String, dynamic>>('settings/datasiswa.php');
    } catch (e) {
      galat = e;
    }

    expect(galat, isA<DioException>());
    expect((galat! as DioException).error, isA<SessionExpiredException>());
    expect(prefs.getString(AppConstant.keyLoginSession), isNull);
  });
}
