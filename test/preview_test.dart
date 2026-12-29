import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vengame/api.dart';
import 'package:vengame/main.dart';

void main() {
  testWidgets('preview', (tester) async {
    HttpOverrides.global = null;
    debugDisableShadows = false;
    SharedPreferences.setMockInitialValues({'hidden_games': ['x']});
    tester.view
      ..devicePixelRatio = 3
      ..physicalSize = const Size(1080, 2340);
    final key = GlobalKey();
    var fail = false;
    var delay = Duration.zero;
    Widget app() => RepaintBoundary(key: key, child: VenGameApp(key: UniqueKey(), api: Api('https://game-hall-web.sunososobro.workers.dev', client: MockClient((_) async {
      if (delay > Duration.zero) await Future<void>.delayed(delay);
      return http.Response.bytes(File('test/games.json').readAsBytesSync(), fail ? 500 : 200);
    }))));
    Future<void> shot(String name) async {
      await tester.runAsync(() async {
        final image = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        File('preview/$name.png')..createSync(recursive: true)..writeAsBytesSync(data!.buffer.asUint8List());
      });
    }
    await tester.runAsync(() async {
      final text = FontLoader('Roboto');
      for (final w in ['Regular', 'Bold', 'Black']) {
        text.addFont(File('/usr/share/fonts/opentype/noto/NotoSansCJK-$w.ttc').readAsBytes().then((b) => ByteData.sublistView(b)));
      }
      await text.load();
      await (FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
    });
    await tester.pumpWidget(app());
    for (var i = 0; i < 12; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
      await tester.pump(const Duration(milliseconds: 300));
    }
    await shot('list');
    await tester.tap(find.byTooltip('遊戲介紹').at(2));
    await tester.pumpAndSettle();
    await shot('details');
    await tester.tapAt(const Offset(100, 40));
    await tester.pumpAndSettle();
    await tester.tap(find.text('益智'));
    await tester.pumpAndSettle();
    await shot('empty');
    fail = true;
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await shot('error');
    fail = false;
    delay = const Duration(seconds: 2);
    await tester.pumpWidget(app());
    await tester.pump(const Duration(milliseconds: 100));
    await shot('loading');
    await tester.pump(const Duration(seconds: 3));
    debugDisableShadows = true;
    tester.view.reset();
  });
}
