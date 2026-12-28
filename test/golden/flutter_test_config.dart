import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'tolerant_comparator.dart';

/// Loads bundled fonts so goldens do not depend on the machine's fonts.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  Future<ByteData> read(String name) async =>
      ByteData.sublistView(await File('test/fonts/$name').readAsBytes());
  for (final family in ['Roboto', '.SF UI Text', 'CupertinoSystemText']) {
    final loader = FontLoader(family)
      ..addFont(read('Roboto-Regular.ttf'))
      ..addFont(read('Roboto-Medium.ttf'))
      ..addFont(read('Roboto-Bold.ttf'));
    await loader.load();
  }
  await (FontLoader(
    'NotoSansKhmer',
  )..addFont(read('NotoSansKhmer.ttf'))).load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(read('MaterialIcons-Regular.otf'))).load();
  if (goldenFileComparator case final LocalFileComparator local) {
    goldenFileComparator = TolerantComparator(
      local.basedir.resolve('golden_test.dart'),
    );
  }
  await testMain();
}
