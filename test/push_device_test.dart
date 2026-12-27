import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_partner/firebase_options.dart';
import 'package:go_partner/helpers/networking/push_device.dart';

void main() {
  test('Android uses the Firebase project of google-services.json, the one the server sends through', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final file = jsonDecode(File('android/app/google-services.json').readAsStringSync()) as Map<String, dynamic>;
    final client = (file['client'] as List).firstWhere(
      (c) => c['client_info']['android_client_info']['package_name'] == 'com.smartvesion.fasakhaninja_delegate',
    );
    final options = DefaultFirebaseOptions.currentPlatform;
    expect(options.projectId, 'fasakhaninjatest');
    expect(options.projectId, file['project_info']['project_id']);
    expect(options.messagingSenderId, file['project_info']['project_number']);
    expect(options.storageBucket, file['project_info']['storage_bucket']);
    expect(options.appId, client['client_info']['mobilesdk_app_id']);
    expect(options.apiKey, client['api_key'][0]['current_key']);
  });

  test('iOS uses the Firebase project of GoogleService-Info.plist', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final plist = File('ios/Runner/GoogleService-Info.plist').readAsStringSync();
    String? value(String key) => RegExp('<key>$key</key>\\s*<string>([^<]*)</string>').firstMatch(plist)?.group(1);
    final options = DefaultFirebaseOptions.currentPlatform;
    expect(options.projectId, value('PROJECT_ID'));
    expect(options.messagingSenderId, value('GCM_SENDER_ID'));
    expect(options.storageBucket, value('STORAGE_BUCKET'));
    expect(options.appId, value('GOOGLE_APP_ID'));
    expect(options.apiKey, value('API_KEY'));
    expect(options.iosBundleId, value('BUNDLE_ID'));
  });

  test('saves the device once, and again when Firebase replaces it', () async {
    final refreshed = StreamController<String>();
    final saved = <String>[];
    final device = PushDevice(
      token: () async => 'first',
      refreshed: refreshed.stream,
      signedIn: () => true,
      save: (t) async {
        saved.add(t);
        return true;
      },
    );
    await device.start();
    refreshed.add('first');
    refreshed.add('second');
    await Future<void>.delayed(Duration.zero);
    expect(saved, ['first', 'second']);
    await device.stop();
    await refreshed.close();
  });

  test('sends nothing when signed out, and a Firebase failure does not break the app', () async {
    final saved = <String>[];
    Future<bool> save(String t) async {
      saved.add(t);
      return true;
    }

    await PushDevice(token: () async => 'x', refreshed: const Stream.empty(), signedIn: () => false, save: save).start();
    await PushDevice(token: () async => throw StateError('offline'), refreshed: const Stream.empty(), signedIn: () => true, save: save).start();
    expect(saved, isEmpty);
  });
}
