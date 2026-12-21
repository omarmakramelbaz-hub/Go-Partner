import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_partner/helpers/networking/urls.dart';

void main() {
  test('the app talks to the live website', () {
    expect(Urls.baseUrl, 'https://faskhansta.com/api/');
    expect(Urls.siteOrigin, 'https://faskhansta.com');
    expect(Urls.pusherAuth, 'https://faskhansta.com/api/pusher/auth');
  });

  // The old domain expired and now shows someone else's page: a phone number or password must never go there.
  test('no running code uses the expired domain', () {
    final used = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) => file.readAsLinesSync().any(
              (line) => !line.trimLeft().startsWith('//') && line.contains('https://fasakhaninja.com'),
            ))
        .map((file) => file.path);
    expect(used, isEmpty);
  });
}
