import 'dart:io';

import 'package:flutter/services.dart';

/// Loads the fonts in ../test/fonts, so images do not depend on the machine.
Future<void> loadScreenshotFonts() async {
  final files = [
    for (final file in Directory('../test/fonts').listSync())
      if (RegExp(r'\.(ttf|otf)$').hasMatch(file.path)) file as File,
  ];
  Future<void> load(String family, String prefix) async {
    final loader = FontLoader(family);
    for (final file in files) {
      if (file.uri.pathSegments.last.startsWith(prefix)) {
        loader.addFont(
          Future.value(ByteData.sublistView(file.readAsBytesSync())),
        );
      }
    }
    await loader.load();
  }

  for (final family in ['Roboto', '.SF UI Text', 'CupertinoSystemText']) {
    await load(family, 'Roboto');
  }
  await load('NotoSansKhmer', 'NotoSansKhmer');
  await load('MaterialIcons', 'MaterialIcons');
}
