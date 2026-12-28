import 'package:flutter/material.dart';

import '../models/game.dart';

class GameCard extends StatelessWidget {
  const GameCard({super.key, required this.game, required this.onTap});

  static const _coverSize = 72.0;

  final Game game;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          onTap: onTap,
          leading: SizedBox.square(
            dimension: _coverSize,
            child: Image.network(
              game.cover.toString(),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(Icons.videogame_asset),
            ),
          ),
          title: Text(game.title),
          subtitle: Text('${game.summary}\n${game.category}・${game.age}'),
          isThreeLine: true,
        ),
      );
}
