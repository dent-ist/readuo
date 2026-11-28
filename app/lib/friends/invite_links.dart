import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

const inviteHost = 'readuo-b2f24.web.app';

String inviteLink(String code) {
  if (!RegExp(r'^[A-Z0-9]{6}$').hasMatch(code)) {
    throw ArgumentError.value(code, 'code', 'Expected a six-character code');
  }
  return Uri.https(inviteHost, '/invite/$code').toString();
}

/// Extracts the invite code from a Play install referrer such as
/// `invite=ABC123`. Anything else (ads, organic installs) returns null.
String? inviteCodeFromReferrer(String? referrer) {
  if (referrer == null || referrer.length > 200) return null;
  for (final part in referrer.split('&')) {
    final pair = part.split('=');
    if (pair.length == 2 && pair[0] == 'invite') {
      final code = Uri.decodeComponent(pair[1]);
      return RegExp(r'^[A-Z0-9]{6}$').hasMatch(code) ? code : null;
    }
  }
  return null;
}

String? inviteCodeFromLink(String link) {
  final uri = Uri.tryParse(link);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host != inviteHost ||
      uri.userInfo.isNotEmpty ||
      uri.port != 443 ||
      uri.hasQuery ||
      uri.hasFragment)
    return null;
  final match = RegExp(r'^/invite/([A-Z0-9]{6})$').firstMatch(uri.path);
  return match?.group(1);
}

class InviteLinks extends ChangeNotifier {
  InviteLinks({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('com.zipdosa.readuo/invites');

  static const _referrerCheckedKey = 'install_referrer_checked';

  final MethodChannel _channel;
  String? _pendingCode;
  String? get pendingCode => _pendingCode;
  String? _referrerCode;
  String _pendingSource = 'link';

  /// How the pending invite arrived: `link` or `install`.
  String get pendingSource => _pendingSource;

  Future<void> initialize() async {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'openInvite' && call.arguments is String) {
        accept(call.arguments as String);
      }
    });
    try {
      final initial = await _channel.invokeMethod<String>('initialInvite');
      if (initial != null) {
        accept(initial);
      } else {
        await _checkInstallReferrer();
      }
    } on MissingPluginException {
      return;
    }
  }

  /// Once per install, reads the Play referrer so a friend who installed from
  /// an invite page lands on that invitation after signing in.
  Future<void> _checkInstallReferrer() async {
    try {
      final preferences = SharedPreferencesAsync();
      if (await preferences.getBool(_referrerCheckedKey) == true) return;
      final code = inviteCodeFromReferrer(
        await _channel.invokeMethod<String>('installReferrer'),
      );
      if (code == null) {
        await preferences.setBool(_referrerCheckedKey, true);
        return;
      }
      _referrerCode = code;
      _pendingSource = 'install';
      _pendingCode = code;
      notifyListeners();
    } on MissingPluginException {
      return;
    } catch (_) {}
  }

  void accept(String link) {
    final code = inviteCodeFromLink(link);
    if (code == null || code == _pendingCode) return;
    _pendingSource = 'link';
    _pendingCode = code;
    notifyListeners();
  }

  void consume(String code) {
    if (_pendingCode == code) _pendingCode = null;
    if (_referrerCode == code) {
      _referrerCode = null;
      SharedPreferencesAsync().setBool(_referrerCheckedKey, true).catchError((
        Object _,
      ) {});
    }
  }

  @override
  void dispose() {
    _channel.setMethodCallHandler(null);
    super.dispose();
  }
}
