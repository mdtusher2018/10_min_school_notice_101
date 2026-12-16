/// The one place that knows the API's paths. Used by repositories and by the
/// mock server, so the contract can't drift between them.
abstract final class ApiEndpoints {
  static const notices = '/notices';
  static const readAll = '/notices/read-all';
  static String markRead(String id) => '/notices/$id/read';
  static String markUnread(String id) => '/notices/$id/unread';

  /// Matches `/notices/{id}/read` and `/notices/{id}/unread` (mock routing).
  static final noticeAction = RegExp(r'^/notices/([^/]+)/(read|unread)$');
}
