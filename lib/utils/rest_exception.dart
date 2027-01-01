class RestException implements Exception {
  final String message;
  final String errorCode;

  RestException(this.message, this.errorCode);

  static const String RESPONSE_USER_NOT_FOUND = "00";
  static const String RESPONSE_SUCCESS = "01";
  static const String RESPONSE_ERROR = "02";
  static const String RESPONSE_UPDATE_APP = "98";
  static const String RESPONSE_MAINTENANCE = "99";

  static const String RESPONSE_MESSAGE_USER_NOT_FOUND = 'User Not Found';

  /// Backend menjawab "User Not Found" ketika kunci sesi tidak dikenal lagi.
  /// Pesan ini tidak pernah mengikuti `errCode` tertentu, jadi isinya yang
  /// jadi penanda, bukan kodenya.
  static bool isUnknownSessionMessage(String? message) {
    if (message == null) return false;
    return message.trim().toLowerCase() ==
        RESPONSE_MESSAGE_USER_NOT_FOUND.toLowerCase();
  }

  static const int CODE_UPDATE_APP = 98;
  static const int CODE_MAINTENANCE = 99;
  static const int CODE_ERROR_UNKNOWN = 999;
  static const int CODE_USER_NOT_FOUND = 0;
}

class SessionExpiredException implements Exception {
  final String message;

  SessionExpiredException([this.message = 'Sesi tidak valid atau telah kadaluarsa']);
}
