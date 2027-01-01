import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:rabbaanii_portal/di/providers.dart';
import 'package:rabbaanii_portal/models/service_injection.dart';
import 'package:rabbaanii_portal/models/user/login.dart';
import 'package:rabbaanii_portal/models/user/user_service.dart';
import 'package:rabbaanii_portal/presentation/login/login_controller.dart';
import 'package:rabbaanii_portal/res/strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeUserService implements UserService {
  _FakeUserService(this._login);

  final List<Login> _login;

  @override
  Future<List<Login>> parentLogin(String phoneNumber, String password) async {
    return _login;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('login dengan ingat saya tidak menulis kata sandi ke perangkat', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        firebaseMessagingProvider.overrideWith(
          (ref) => throw StateError('firebase tidak tersedia di test'),
        ),
        userServiceProvider.overrideWithValue(
          _FakeUserService(
            <Login>[
              const Login(
                key: 'aaaaaaaabbbbbbbbccccccccdddddddd',
                user: '08123456789',
                master: '08123456789',
                packages: 1,
              ),
            ],
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(loginControllerProvider, (_, __) {});
    addTearDown(subscription.close);

    await container.read(loginControllerProvider.notifier).parentLogin(
          phoneNumber: '08123456789',
          password: 'sandi-rahasia',
          rememberMe: true,
        );

    expect(prefs.getString(AppConstant.keyRememberMe), 'true');
    expect(prefs.getString(AppConstant.keySavedPhone), '08123456789');
    expect(prefs.getString(AppConstant.keyRememberedSession), isNotNull);
    expect(prefs.getString('saved_password'), isNull);

    final seluruhNilai = prefs
        .getKeys()
        .map((key) => prefs.getString(key) ?? '')
        .join('|');
    expect(seluruhNilai.contains('sandi-rahasia'), isFalse);
  });

  test('login tanpa ingat saya membersihkan sisa sesi yang diingat', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      'saved_password': 'sandi-lama',
    });
    final prefs = await SharedPreferences.getInstance();

    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        firebaseMessagingProvider.overrideWith(
          (ref) => throw StateError('firebase tidak tersedia di test'),
        ),
        userServiceProvider.overrideWithValue(
          _FakeUserService(
            <Login>[
              const Login(key: 'token-abc', user: '08123456789', packages: 1),
            ],
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(loginControllerProvider, (_, __) {});
    addTearDown(subscription.close);

    await container.read(loginControllerProvider.notifier).parentLogin(
          phoneNumber: '08123456789',
          password: 'sandi-rahasia',
        );

    expect(prefs.getString(AppConstant.keyRememberMe), isNull);
    expect(prefs.getString(AppConstant.keySavedPhone), isNull);
    expect(prefs.getString(AppConstant.keyRememberedSession), isNull);
    expect(prefs.getString('saved_password'), isNull);
  });
}
