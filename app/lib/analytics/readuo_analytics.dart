import 'package:firebase_analytics/firebase_analytics.dart';

/// Where analytics events go. Tests and debug builds use [NoopAnalyticsSink].
abstract class AnalyticsSink {
  Future<void> log(String name, Map<String, Object>? parameters);
}

class NoopAnalyticsSink implements AnalyticsSink {
  const NoopAnalyticsSink();
  @override
  Future<void> log(String name, Map<String, Object>? parameters) async {}
}

class FirebaseAnalyticsSink implements AnalyticsSink {
  FirebaseAnalyticsSink(this._analytics);
  final FirebaseAnalytics _analytics;
  @override
  Future<void> log(String name, Map<String, Object>? parameters) =>
      _analytics.logEvent(name: name, parameters: parameters);
}

/// Privacy-safe funnel events. Never pass names, emails, invite codes, titles,
/// ISBNs, UIDs or any other personal or user-written content as parameters.
class ReaduoAnalytics {
  ReaduoAnalytics._();

  static AnalyticsSink sink = const NoopAnalyticsSink();

  static void log(String name, [Map<String, Object>? parameters]) {
    try {
      sink.log(name, parameters).catchError((Object _) {});
    } catch (_) {}
  }

  static void signedIn() => log('login', {'method': 'google'});
  static void profileCompleted() => log('profile_completed');
  static void firstBookStep(String result) =>
      log('first_book_step', {'result': result});
  static void bookAdded(String source) => log('book_added', {'source': source});
  static void inviteShared() => log('invite_shared');
  static void inviteOpened(String via) => log('invite_opened', {'via': via});
  static void friendRequestSent() => log('friend_request_sent');
  static void friendRequestAccepted() => log('friend_request_accepted');
}
