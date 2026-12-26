import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Anything inside the app can be read by whoever downloads it, so a server key must never be there.
void main() {
  test('the app holds no server private key', () {
    final marker = ['-----BEGIN', 'PRIVATE', 'KEY-----'].join(' ');
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') || f.path.endsWith('.json'));
    expect(files, isNotEmpty);
    expect(files.where((f) => f.readAsStringSync().contains(marker)).map((f) => f.path), isEmpty);
  });
}
