import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vengame/api.dart';
import 'package:vengame/main.dart';
import 'package:vengame/theme.dart';

Map<String, String> game(String id, {String title = '方塊'}) =>
    {'id': id, 'url': 'https://a.example/', 'title': title, 'summary': '介紹', 'category': '益智', 'age': '普', 'cover': '/covers/1.png'};

http.Response gamesResponse(List<Map<String, String>> games) =>
    http.Response.bytes(utf8.encode(jsonEncode({'games': games})), 200);

Api apiWith(List<Map<String, String>> games) =>
    Api('https://api.example', client: MockClient((_) async => gamesResponse(games)));

Api fakeApi() => apiWith([game('1')]);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('只允許遊戲自己的 https 網域', () async {
    final game = (await fakeApi().games()).single;
    expect(game.allows(Uri.parse('https://a.example/level2')), isTrue);
    for (final url in ['http://a.example/', 'https://b.example/', 'intent://x', 'market://details']) {
      expect(game.allows(Uri.parse(url)), isFalse, reason: url);
    }
  });

  testWidgets('清單與分類篩選', (tester) async {
    await tester.pumpWidget(VenGameApp(api: fakeApi()));
    await tester.pumpAndSettle();
    expect(find.text('方塊'), findsOneWidget);
    await tester.tap(find.text('動作'));
    await tester.pumpAndSettle();
    expect(find.text('方塊'), findsNothing);
    expect(find.text('目前沒有遊戲'), findsOneWidget);
  });

  testWidgets('隱藏的遊戲不出現，可以取消', (tester) async {
    SharedPreferences.setMockInitialValues({'hidden_games': ['1']});
    await tester.pumpWidget(VenGameApp(api: fakeApi()));
    await tester.pumpAndSettle();
    expect(find.text('方塊'), findsNothing);
    await tester.tap(find.text('取消隱藏'));
    await tester.pumpAndSettle();
    expect(find.text('方塊'), findsOneWidget);
  });

  testWidgets('360dp 手機：兩欄、長標題與放大字體都不溢出', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(360, 740);
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const titles = ['Pulse Anything Rhythm', 'Supercalifragilisticexpialidocious Adventures Of The Longest Title', '兵臨城下：陳倉之戰'];
    await tester.pumpWidget(VenGameApp(api: apiWith([for (final title in titles) game(title, title: title)])));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final first = tester.getTopLeft(find.byKey(const ValueKey('Pulse Anything Rhythm')));
    final second = tester.getTopLeft(find.byKey(ValueKey(titles[1])));
    expect(second.dy, first.dy);
    expect(second.dx, greaterThan(first.dx));
    expect(find.text('益智・普'), findsNWidgets(titles.length));
  });

  testWidgets('介紹視窗看得到簡介與分級', (tester) async {
    await tester.pumpWidget(VenGameApp(api: fakeApi()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('遊戲介紹'));
    await tester.pumpAndSettle();
    expect(find.text('介紹'), findsOneWidget);
    expect(find.text('分類：益智　分級：普'), findsOneWidget);
    expect(find.text('開始玩'), findsOneWidget);
  });

  testWidgets('連不上可以重試', (tester) async {
    var calls = 0;
    final api = Api('https://api.example', client: MockClient((_) async => calls++ == 0 ? http.Response('', 500) : gamesResponse([game('1')])));
    await tester.pumpWidget(VenGameApp(api: api));
    await tester.pumpAndSettle();
    await tester.tap(find.text('再試一次'));
    await tester.pumpAndSettle();
    expect(find.text('方塊'), findsOneWidget);
  });

  test('共用的預設封面不算自己的封面', () async {
    final games = await apiWith([game('1'), {...game('2'), 'cover': '/covers/default.png'}]).games();
    expect(games.map((g) => g.hasOwnCover), [true, false]);
  });

  test('相鄰卡片不同色', () {
    final colors = assignColors([for (var i = 0; i < 40; i++) 'game-$i']).values.toList();
    for (var i = 2; i < colors.length; i++) {
      expect(colors[i], isNot(colors[i - 1]));
      expect(colors[i], isNot(colors[i - 2]));
    }
  });
}
