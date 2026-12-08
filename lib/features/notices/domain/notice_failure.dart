/// Why a notice call failed. The data layer turns every Dio error into one of
/// these; the screen maps each to friendly text and never shows the raw error.
sealed class NoticeFailure implements Exception {
  const NoticeFailure();
}

/// No connection, or it dropped.
final class OfflineFailure extends NoticeFailure {
  const OfflineFailure();
}

/// The server answered with an error status.
final class ServerFailure extends NoticeFailure {
  const ServerFailure(this.statusCode);

  final int? statusCode;
}

/// Anything else, such as a malformed response.
final class UnexpectedFailure extends NoticeFailure {
  const UnexpectedFailure();
}
