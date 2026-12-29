import 'package:flutter/material.dart';

import 'api.dart';
import 'config.dart';
import 'screens/game_list.dart';
import 'theme.dart';

void main() => runApp(VenGameApp(api: Api(apiBaseUrl)));

class VenGameApp extends StatelessWidget {
  const VenGameApp({super.key, required this.api});

  final Api api;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'VenGame',
        theme: appTheme,
        home: GameListScreen(api: api),
      );
}
