import 'package:rabbaanii_portal/res/strings.dart';
import 'package:rabbaanii_portal/utils/remembered_session.dart';
import 'package:rabbaanii_portal/utils/shared_preferences_helper.dart';

typedef SessionKeyProbe = Future<bool> Function(String key);
typedef SessionRedirect = Future<void> Function();

/// Penjaga sesi tersimpan.
///
/// Backend `geten/` memutar kunci sesi satu kali per akun lama ketika wali
/// masuk dari perangkat lain. Kunci lama lalu tidak dikenal lagi dan backend
/// menjawab "User Not Found" -- sebagai respons sukses, tanpa field `data`.
/// Aplikasi harus membacanya sebagai "sesi tidak valid", membuang semua jejak
/// sesi di perangkat, lalu mengembalikan pengguna ke layar login.
///
/// Kelas ini memegang tiga hal: memeriksa apakah kunci sesi masih dikenal
/// server, membersihkan sesi tersimpan, dan mengarahkan ke layar login.
class SessionGuard {
  SessionGuard({
    required SharedPreferencesHelper pref,
    required SessionKeyProbe probe,
    required SessionRedirect redirect,
  })  : _pref = pref,
        _probe = probe,
        _redirect = redirect;

  final SharedPreferencesHelper _pref;
  final SessionKeyProbe _probe;
  final SessionRedirect _redirect;

  bool _handling = false;
  bool _restoreChecked = false;
  String? _probedKey;
  bool? _sessionKnown;
  String? _handledKey;

  String? get storedKey {
    final session = RememberedSession(_pref).activeSession();
    final key = session?['key']?.toString().trim() ?? '';
    if (key.isEmpty || key.toLowerCase() == 'null') return null;
    return key;
  }

  /// True kalau server masih mengenal kunci sesi yang diberikan.
  ///
  /// Bila pemeriksaan gagal karena jaringan, hasilnya `true`: sesi yang tidak
  /// bisa dibuktikan tidak valid tidak boleh dibuang hanya karena koneksi
  /// sedang buruk.
  Future<bool> isSessionKnown(String key) async {
    if (key.isEmpty) return false;
    if (_probedKey == key && _sessionKnown != null) return _sessionKnown!;
    bool known;
    try {
      known = await _probe(key);
    } catch (_) {
      return true;
    }
    _probedKey = key;
    _sessionKnown = known;
    return known;
  }

  Future<void> clearStoredSession() async {
    await Future.wait(<Future<void>>[
      _pref.remove(AppConstant.keyLoginSession),
      _pref.remove(AppConstant.keyRememberedSession),
      _pref.remove(AppConstant.keyRememberMe),
      _pref.remove(AppConstant.keySavedPhone),
      _pref.remove(AppConstant.keyLegacySavedPassword),
    ]);
  }

  /// Membuang sesi tersimpan lalu mengembalikan pengguna ke layar login.
  ///
  /// Dipanggil hanya sekali untuk satu kunci sesi, supaya beberapa permintaan
  /// yang gagal bersamaan tidak mengarahkan pengguna bolak-balik.
  Future<void> handleUnknownSession() async {
    if (_handling) return;
    final key = storedKey;
    if (key == null) return;
    if (key == _handledKey) return;
    _handling = true;
    try {
      await clearStoredSession();
      _handledKey = key;
      await _redirect();
    } finally {
      _handling = false;
    }
  }

  /// Memulihkan sesi tersimpan dan memastikan `login_session` tidak basi.
  ///
  /// Pemeriksaan ke server hanya dilakukan sekali saat aplikasi dibuka.
  /// Setelah itu sesi yang baru saja dibuat lewat login tidak diperiksa lagi,
  /// supaya login yang berhasil tidak langsung dibuang karena pemeriksaan
  /// kedua.
  ///
  /// Sesi yang dipakai aplikasi adalah `login_session`; sesi yang diingat
  /// ("Ingat Saya") hanya cadangan. Setelah sesi tervalidasi, sesi yang sama
  /// ditulis ke `login_session` supaya aplikasi tidak memakai kunci lama.
  ///
  /// Sesi yang diingat tidak dibuang selama masih valid: kalau `login_session`
  /// sudah basi tetapi sesi yang diingat masih dikenal server, sesi yang
  /// diingat yang dipakai.
  Future<bool> restoreSession() async {
    if (_restoreChecked) {
      await _writeLoginSession(RememberedSession(_pref).activeSession());
      return true;
    }
    _restoreChecked = true;

    final remembered = RememberedSession(_pref);
    final active = remembered.activeSession();
    final activeKey = RememberedSession.sessionKey(active);
    if (activeKey == null) return false;

    if (await isSessionKnown(activeKey)) {
      await _writeLoginSession(active);
      return true;
    }

    final rememberedSession = remembered.rememberedSession;
    final rememberedKey = RememberedSession.sessionKey(rememberedSession);
    if (rememberedKey != null &&
        rememberedKey != activeKey &&
        await isSessionKnown(rememberedKey)) {
      await _writeLoginSession(rememberedSession);
      return true;
    }

    await clearStoredSession();
    return false;
  }

  Future<void> _writeLoginSession(Map<String, dynamic>? session) async {
    if (session == null) return;
    final key = RememberedSession.sessionKey(session);
    final stored = _pref.getObject<Map<String, dynamic>>(
      AppConstant.keyLoginSession,
    );
    if (RememberedSession.sessionKey(stored) == key) return;
    await _pref.setObject(AppConstant.keyLoginSession, session);
  }

  /// Dipanggil setelah login berhasil.
  ///
  /// Kunci sesi baru dibuatkan server, jadi pemeriksaan ulang ke server
  /// tidak perlu dilakukan -- dan justru berbahaya, karena kunci yang
  /// dipakai wali tanpaSantri aktif memang tidak dikenal `dataaccountwali.php`.
  void markSessionSaved() {
    _restoreChecked = true;
    _probedKey = null;
    _sessionKnown = null;
    _handledKey = null;
  }
}
