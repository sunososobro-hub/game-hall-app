import 'package:flutter/material.dart';

import '../api.dart';
import '../config.dart';
import '../models/game.dart';
import '../widgets/game_card.dart';
import 'game_view.dart';

class GameListScreen extends StatefulWidget {
  const GameListScreen({super.key, required this.api});

  final Api api;

  @override
  State<GameListScreen> createState() => _GameListScreenState();
}

class _GameListScreenState extends State<GameListScreen> {
  late Future<List<Game>> _games = widget.api.games();
  String? _category;

  Future<void> _reload() async {
    final next = widget.api.games();
    setState(() {
      _games = next;
    });
    await next.then<void>((_) {}, onError: (_) {});
  }

  void _open(Game game) {
    widget.api.click(game.id);
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => GameViewScreen(api: widget.api, game: game)));
  }

  Widget _chip(String label, String? value) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: ChoiceChip(
          label: Text(label),
          selected: _category == value,
          onSelected: (_) => setState(() => _category = value),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('VenGame')),
        body: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(4),
              child: Row(children: [_chip('全部', null), for (final c in categories) _chip(c, c)]),
            ),
            Expanded(
              child: FutureBuilder<List<Game>>(
                future: _games,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: FilledButton(onPressed: _reload, child: const Text('連不上，再試一次')));
                  }
                  final games = [
                    for (final game in snapshot.data!)
                      if (_category == null || game.category == _category) game,
                  ];
                  return RefreshIndicator(
                    onRefresh: _reload,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        if (games.isEmpty) const ListTile(title: Text('目前沒有遊戲')),
                        for (final game in games) GameCard(game: game, onTap: () => _open(game)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
}
