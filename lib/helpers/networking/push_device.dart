import 'dart:async';
import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../hive/hive_methods.dart';
import 'api_helper.dart';
import 'urls.dart';

/// Tells the server which device the signed-in partner uses, so order and chat notices reach it. Login already sends the
/// device, but it can be missing there (first launch, no permission yet) and Firebase may replace it at any time.
class PushDevice {
  PushDevice({Future<String?> Function()? token, Stream<String>? refreshed, Future<bool> Function(String)? save, bool Function()? signedIn})
    : _token = token ?? (() => FirebaseMessaging.instance.getToken()),
      _refreshed = refreshed,
      _save = save ?? _post,
      _signedIn = signedIn ?? (() => HiveMethods.getToken() != null);

  final Future<String?> Function() _token;
  final Stream<String>? _refreshed;
  final Future<bool> Function(String) _save;
  final bool Function() _signedIn;
  StreamSubscription<String>? _subscription;
  String? _saved;

  Future<void> start() async {
    if (kIsWeb) return;
    try {
      _subscription ??= (_refreshed ?? FirebaseMessaging.instance.onTokenRefresh).listen(_register);
      await _register(await _token().timeout(const Duration(seconds: 15)));
    } catch (error) {
      // Notices are an extra: the app keeps working without them.
      log('push device not registered: $error');
    }
  }

  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  Future<void> _register(String? token) async {
    if (token == null || token.isEmpty || token == _saved || !_signedIn()) return;
    try {
      if (await _save(token)) _saved = token;
    } catch (error) {
      log('push device not registered: $error');
    }
  }

  static Future<bool> _post(String token) async {
    final response = await ApiHelper.instance.post(Urls.delegateDevice, body: {'fcm_id': token});
    return response.state == ResponseState.complete;
  }
}
