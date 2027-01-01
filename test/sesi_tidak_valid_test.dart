import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:rabbaanii_portal/di/providers.dart';
import 'package:rabbaanii_portal/presentation/home/home_screen.dart';
import 'package:rabbaanii_portal/presentation/login/login_screen.dart';
import 'package:rabbaanii_portal/res/strings.dart';
import 'package:rabbaanii_portal/routing/app_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.responses);

  final Map<String, Map<String, dynamic>> responses;
  final List<String> requests = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options.path);
    final body =
        responses[options.path] ?? responses['*'] ?? const <String, dynamic>{};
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

const Map<String, dynamic> _userNotFound = <String, dynamic>{
  'status': 'true',
  'errCode': '00',
  'msg': 'User Not Found',
};

const Map<String, dynamic> _userNotFoundErrCodeSukses = <String, dynamic>{
  'status': 'true',
  'errCode': '01',
  'msg': 'User Not Found',
};

const Map<String, dynamic> _sesiAman = <String, dynamic>{
  'status': 'true',
  'errCode': '01',
  'msg': 'Success',
  'data': <dynamic>[],
};

Future<ProviderContainer> _siapkanContainer(
  Map<String, Map<String, dynamic>> responses,
) async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    AppConstant.keyLoginSession: jsonEncode(<String, dynamic>{
      'key': _kunciSesi,
      'user': '08123456789',
      'packages': 1,
    }),
    AppConstant.keyRememberedSession: jsonEncode(<String, dynamic>{
      'key': _kunciSesi,
      'user': '08123456789',
      'packages': 1,
    }),
    AppConstant.keyRememberMe: 'true',
    AppConstant.keySavedPhone: '08123456789',
  });
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer(
    overrides: <Override>[
      sharedPreferencesProvider.overrideWithValue(prefs),
    ],
  );
  container.read(dioProvider).httpClientAdapter = _FakeAdapter(responses);
  return container;
}

Widget _aplikasi(ProviderContainer container) {
  return UncontrolledProviderScope(
    container: container,
    child: Consumer(
      builder: (BuildContext context, WidgetRef ref, Widget? child) {
        return MaterialApp.router(routerConfig: ref.watch(goRouterProvider));
      },
    ),
  );
}

Future<void> _pompa(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'respons User Not Found dengan errCode 00 mengembalikan pengguna ke layar login',
      (tester) async {
    final container = await _siapkanContainer(<String, Map<String, dynamic>>{
      '*': _userNotFound,
    });
    addTearDown(container.dispose);

    await tester.pumpWidget(_aplikasi(container));
    await _pompa(tester);
    // ignore: avoid_print
    print('LOKASI: ' +
        container
            .read(goRouterProvider)
            .routerDelegate
            .currentConfiguration
            .uri
            .toString());

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets(
      'respons User Not Found dengan errCode sukses mengembalikan pengguna ke layar login',
      (tester) async {
    final container = await _siapkanContainer(<String, Map<String, dynamic>>{
      '*': _userNotFoundErrCodeSukses,
    });
    addTearDown(container.dispose);

    await tester.pumpWidget(_aplikasi(container));
    await _pompa(tester);

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('respons normal tidak mengembalikan pengguna ke layar login',
      (tester) async {
    final container = await _siapkanContainer(<String, Map<String, dynamic>>{
      '*': _sesiAman,
    });
    addTearDown(container.dispose);

    await tester.pumpWidget(_aplikasi(container));
    await _pompa(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });
}
