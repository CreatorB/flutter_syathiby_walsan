import 'package:rabbaanii_portal/models/user/login.dart';
import 'package:rabbaanii_portal/res/strings.dart';
import 'package:rabbaanii_portal/utils/shared_preferences_helper.dart';

class RememberedSession {
  const RememberedSession(this._pref);

  final SharedPreferencesHelper _pref;

  bool get isEnabled => _pref.getString(AppConstant.keyRememberMe) == 'true';

  String? get phone => _pref.getString(AppConstant.keySavedPhone);

  String? get token => _sessionKey(rememberedSession);

  Map<String, dynamic>? get rememberedSession {
    try {
      return _pref.getObject<Map<String, dynamic>>(
        AppConstant.keyRememberedSession,
      );
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic>? activeSession() {
    Map<String, dynamic>? active;
    try {
      active = _pref.getObject<Map<String, dynamic>>(AppConstant.keyLoginSession);
    } catch (_) {
      active = null;
    }
    if (_sessionKey(active) != null) return active;
    final remembered = rememberedSession;
    if (_sessionKey(remembered) != null) return remembered;
    return null;
  }

  static String? _sessionKey(Map<String, dynamic>? session) {
    final value = session?['key']?.toString().trim() ?? '';
    if (value.isEmpty || value.toLowerCase() == 'null') return null;
    return value;
  }

  Future<void> save({required Login login, required String phone}) async {
    await _pref.remove(AppConstant.keyLegacySavedPassword);
    await _pref.setString(AppConstant.keyRememberMe, 'true');
    await _pref.setString(AppConstant.keySavedPhone, phone);
    await _pref.setObject(AppConstant.keyRememberedSession, login);
  }

  void purgeLegacyPassword() {
    _pref.remove(AppConstant.keyLegacySavedPassword);
  }

  void clear() {
    _pref.remove(AppConstant.keyLegacySavedPassword);
    _pref.remove(AppConstant.keyRememberMe);
    _pref.remove(AppConstant.keySavedPhone);
    _pref.remove(AppConstant.keyRememberedSession);
  }
}
