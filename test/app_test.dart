import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vengame/api.dart';
import 'package:vengame/main.dart';

Api fakeApi() => Api(
      'https://api.example',
      client: MockClient((_) async => http.Response.bytes(
            utf8.encode(jsonEncode({
              'games': [
                {'id': '1', 'url': 'https://a.example/', 'title': '方塊', 'summary': '介紹', 'category': '益智', 'age': '普', 'cover': '/covers/1.png'},
              ],
            })),
            200,
          )),
    );

void main() {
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
}
