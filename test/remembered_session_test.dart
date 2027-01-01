import 'package:flutter_test/flutter_test.dart';
import 'package:rabbaanii_portal/models/user/login.dart';
import 'package:rabbaanii_portal/res/strings.dart';
import 'package:rabbaanii_portal/utils/remembered_session.dart';
import 'package:rabbaanii_portal/utils/shared_preferences_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferencesHelper> _helper(
  Map<String, Object> initial,
) async {
  SharedPreferences.setMockInitialValues(initial);
  final prefs = await SharedPreferences.getInstance();
  return SharedPreferencesHelper(prefs);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ingat saya menyimpan token sesi, bukan kata sandi', () async {
    final helper = await _helper(<String, Object>{});
    final remembered = RememberedSession(helper);

    final login = const Login(
      key: 'aaaaaaaabbbbbbbbccccccccdddddddd',
      user: '08123456789',
      master: '08123456789',
      packages: 1,
    );

    await remembered.save(login: login, phone: '08123456789');

    expect(helper.getString(AppConstant.keyRememberMe), 'true');
    expect(helper.getString(AppConstant.keySavedPhone), '08123456789');
    expect(remembered.isEnabled, isTrue);
    expect(remembered.phone, '08123456789');
    expect(remembered.token, 'aaaaaaaabbbbbbbbccccccccdddddddd');

    final stored = helper.getString(AppConstant.keyRememberedSession) ?? '';
    expect(stored.contains('aaaaaaaabbbbbbbbccccccccdddddddd'), isTrue);
    expect(stored.toLowerCase().contains('password'), isFalse);
  });

  test('kata sandi lama di perangkat dibuang saat menyimpan dan saat start',
      () async {
    final helper = await _helper(<String, Object>{
      'saved_password': 'sandi-lama',
    });
    final remembered = RememberedSession(helper);

    remembered.purgeLegacyPassword();
    expect(helper.getString('saved_password'), isNull);

    await remembered.save(
      login: const Login(key: 'token123', user: '08123456789'),
      phone: '08123456789',
    );
    expect(helper.getString('saved_password'), isNull);
  });

  test('keluar menghapus seluruh jejak ingatan', () async {
    final helper = await _helper(<String, Object>{
      'saved_password': 'sandi-lama',
    });
    final remembered = RememberedSession(helper);

    await remembered.save(
      login: const Login(key: 'token123', user: '08123456789'),
      phone: '08123456789',
    );
    remembered.clear();

    expect(helper.getString(AppConstant.keyRememberMe), isNull);
    expect(helper.getString(AppConstant.keySavedPhone), isNull);
    expect(helper.getString(AppConstant.keyRememberedSession), isNull);
    expect(helper.getString('saved_password'), isNull);
    expect(remembered.isEnabled, isFalse);
    expect(remembered.token, isNull);
    expect(remembered.activeSession(), isNull);
  });

  test('sesi aktif dipakai lebih dulu, sesi diingat jadi cadangan', () async {
    final helper = await _helper(<String, Object>{});
    final remembered = RememberedSession(helper);

    await helper.setObject(
      AppConstant.keyLoginSession,
      const Login(key: 'token-aktif', user: '08123456789'),
    );
    await remembered.save(
      login: const Login(key: 'token-diingat', user: '08123456789'),
      phone: '08123456789',
    );

    expect(remembered.activeSession()?['key'], 'token-aktif');

    await helper.remove(AppConstant.keyLoginSession);

    expect(remembered.activeSession()?['key'], 'token-diingat');
  });

  test('sesi tanpa token tidak dianggap login', () async {
    final helper = await _helper(<String, Object>{});
    final remembered = RememberedSession(helper);

    await helper.setObject(AppConstant.keyLoginSession, const Login(user: '08123456789'));

    expect(remembered.activeSession(), isNull);
  });
}
