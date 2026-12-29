import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../api.dart';
import '../config.dart';
import '../hidden.dart';
import '../models/game.dart';
import '../theme.dart';
import '../widgets/game_card.dart';
import '../widgets/game_details.dart';
import '../widgets/list_states.dart';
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
  Set<String> _hidden = {};

  @override
  void initState() {
    super.initState();
    _loadHidden();
  }

  Future<void> _loadHidden() async {
    final hidden = await HiddenGames.load();
    if (mounted) setState(() => _hidden = hidden);
  }

  Future<void> _unhideAll() async {
    await HiddenGames.clear();
    await _loadHidden();
  }

  Future<void> _reload() async {
    final next = widget.api.games();
    setState(() {
      _games = next;
    });
    await next.then<void>((_) {}, onError: (_) {});
  }

  Future<void> _open(Game game) async {
    widget.api.click(game.id);
    await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => GameViewScreen(api: widget.api, game: game)));
    await _loadHidden();
  }

  Future<void> _details(Game game) async {
    if (await showGameDetails(context, game) == true && mounted) await _open(game);
  }

  Widget _chip(String label, String? value) {
    final selected = _category == value;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        avatar: Icon(
          categoryIcon(value),
          color: selected ? Colors.white : Theme.of(context).colorScheme.primary,
        ),
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _category = value),
      ),
    );
  }

  /// 手機兩欄，寬螢幕再加欄。
  SliverGridDelegate _grid(BuildContext context) {
    const minCardWidth = 240;
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, GameCard.maxTextScale);
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: math.max(2, MediaQuery.sizeOf(context).width ~/ minCardWidth),
      mainAxisExtent: GameCard.height * scale,
      mainAxisSpacing: 16,
      crossAxisSpacing: 14,
    );
  }

  Widget _content(BuildContext context, AsyncSnapshot<List<Game>> snapshot) {
    final grid = _grid(context);
    final padding = EdgeInsets.fromLTRB(16, 8, 16, 24 + MediaQuery.paddingOf(context).bottom);
    final all = snapshot.data;
    // 下拉更新時留著原本的清單
    if (snapshot.connectionState != ConnectionState.done && all == null) {
      return LoadingGrid(gridDelegate: grid, padding: padding);
    }
    if (all == null) {
      return SingleChildScrollView(
        child: Center(
          child: ListMessage(
            icon: Icons.wifi_off_rounded,
            title: '連不上遊戲大廳',
            hint: '檢查一下網路，再試一次。',
            action: '再試一次',
            onAction: _reload,
          ),
        ),
      );
    }
    final colors = assignColors(all.map((game) => game.id));
    final games = [
      for (final game in all)
        if (!_hidden.contains(game.id) && (_category == null || game.category == _category)) game,
    ];
    return RefreshIndicator(
      onRefresh: _reload,
      child: games.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                ListMessage(
                  icon: categoryIcon(_category),
                  title: '目前沒有遊戲',
                  hint: _category == null ? null : '換個分類看看吧。',
                  action: _category == null ? null : '看全部遊戲',
                  onAction: () => setState(() => _category = null),
                ),
              ],
            )
          : GridView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: padding,
              gridDelegate: grid,
              itemCount: games.length,
              itemBuilder: (_, index) {
                final game = games[index];
                return GameCard(
                  key: ValueKey(game.id),
                  game: game,
                  colors: colors[game.id]!,
                  shape: cardShape(index),
                  onTap: () => _open(game),
                  onDetails: () => _details(game),
                );
              },
            ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('VenGame'),
          actions: [
            if (_hidden.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: FilledButton.tonal(onPressed: _unhideAll, child: const Text('取消隱藏')),
              ),
          ],
        ),
        body: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(children: [_chip('全部', null), for (final c in categories) _chip(c, c)]),
            ),
            Expanded(child: FutureBuilder<List<Game>>(future: _games, builder: _content)),
          ],
        ),
      );
}
