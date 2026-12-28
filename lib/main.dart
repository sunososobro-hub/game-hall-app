import 'package:flutter/material.dart';

import 'api.dart';
import 'config.dart';
import 'screens/game_list.dart';

void main() => runApp(VenGameApp(api: Api(apiBaseUrl)));

class VenGameApp extends StatelessWidget {
  const VenGameApp({super.key, required this.api});

  final Api api;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'VenGame',
        theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
        darkTheme: ThemeData(colorSchemeSeed: Colors.deepPurple, brightness: Brightness.dark),
        home: GameListScreen(api: api),
      );
}
