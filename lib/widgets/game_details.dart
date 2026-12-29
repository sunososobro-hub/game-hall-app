import 'package:flutter/material.dart';

import '../models/game.dart';

/// 遊戲介紹；按「開始玩」回傳 true。
Future<bool?> showGameDetails(BuildContext context, Game game) => showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(game.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text('分類：${game.category}　分級：${game.age}'),
              if (game.summary.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(game.summary, style: const TextStyle(fontSize: 16)),
              ],
              const SizedBox(height: 24),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: () => Navigator.pop(sheet, true),
                child: const Text('開始玩', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      ),
    );
