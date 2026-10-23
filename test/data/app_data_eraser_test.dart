import 'package:align/core/store.dart';
import 'package:align/data/app_data_eraser.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/v3_fixtures.dart';

/// DR-05: "delete all data" removes everything the app stores and nothing else.
void main() {
  test('removes every v3 key, kept or removed, and the sentences in v3 form',
      () async {
    final store = realShapedV3();
    await AppDataEraser(store).eraseAll();
    expect(store.keys, isEmpty);
  });

  test(
      'removes every align4 name, including half-written copies and names '
      'from a newer build', () async {
    final store = MemoryStore();
    await store.setString('align4.ledger', '{}');
    await store.setString('align4.ledger.next', '{}');
    await store.setString('align4.from_the_future', '{}');
    await store.setString('align4.migration', '{}');
    await AppDataEraser(store).eraseAll();
    expect(store.keys, isEmpty);
  });

  test('removes staircase keys whatever the drill was called', () async {
    final store = MemoryStore();
    await store.setString('sc_some_drill_nobody_remembers', 'level:9');
    await AppDataEraser(store).eraseAll();
    expect(store.keys, isEmpty);
  });

  test('leaves keys that are not the app\'s own', () async {
    final store = realShapedV3();
    await store.setString('flutter_local_notifications_plugin', 'x');
    await AppDataEraser(store).eraseAll();
    expect(store.keys, {'flutter_local_notifications_plugin'});
  });

  test('erasing an empty store is fine and writes nothing', () async {
    final store = MemoryStore();
    await AppDataEraser(store).eraseAll();
    expect(store.keys, isEmpty);
  });
}
