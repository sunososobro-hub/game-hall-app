import 'package:flutter/material.dart';

const _violet = Color(0xFF6C4DFF);
const _ink = Color(0xFF1E1B2E);
const _background = Color(0xFFF7F7FC);

final appTheme = _build();

ThemeData _build() {
  final scheme = ColorScheme.fromSeed(seedColor: _violet).copyWith(
    primary: _violet,
    surface: _background,
    onSurface: _ink,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: _background,
    appBarTheme: const AppBarTheme(
      backgroundColor: _background,
      foregroundColor: _ink,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(color: _ink, fontSize: 28, fontWeight: FontWeight.w900),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: _ink,
      showCheckmark: false,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      labelStyle: TextStyle(
        fontWeight: FontWeight.w700,
        color: WidgetStateColor.resolveWith((states) => states.contains(WidgetState.selected) ? Colors.white : _ink),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
    ),
  );
}

/// 卡片漸層。左上色要夠深，白字才看得清楚。
class CardColors {
  const CardColors(this.deep, this.bright);

  final Color deep;
  final Color bright;

  LinearGradient get gradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: const [0.3, 1],
        colors: [deep, bright],
      );
}

const cardPalette = [
  CardColors(Color(0xFF7347F5), Color(0xFFB79BFF)),
  CardColors(Color(0xFFE03A4C), Color(0xFFFF9A85)),
  CardColors(Color(0xFF00857A), Color(0xFF45DDBD)),
  CardColors(Color(0xFF1F6BE6), Color(0xFF62CCFF)),
  CardColors(Color(0xFFCF500A), Color(0xFFFFB950)),
  CardColors(Color(0xFFD0277D), Color(0xFFFF90BE)),
  CardColors(Color(0xFF2B843A), Color(0xFF9BE062)),
  CardColors(Color(0xFF3F4FD6), Color(0xFF94A3FF)),
];

/// 顏色主要由 id 決定，同一款遊戲盡量維持同色；避開前幾張用過的，相鄰卡片不會撞色。
Map<String, CardColors> assignColors(Iterable<String> ids) {
  const avoid = 5;
  final recent = <int>[];
  final result = <String, CardColors>{};
  for (final id in ids) {
    var index = id.codeUnits.fold(0, (hash, unit) => (hash * 31 + unit) & 0xFFFFFF) % cardPalette.length;
    while (recent.contains(index)) {
      index = (index + 1) % cardPalette.length;
    }
    recent.add(index);
    if (recent.length > avoid) recent.removeAt(0);
    result[id] = cardPalette[index];
  }
  return result;
}

IconData categoryIcon(String? category) => switch (category) {
      null => Icons.apps_rounded,
      '動作' => Icons.bolt_rounded,
      '益智' => Icons.extension_rounded,
      '策略' => Icons.castle_rounded,
      '休閒' => Icons.sports_esports_rounded,
      '角色扮演' => Icons.shield_rounded,
      _ => Icons.auto_awesome_rounded,
    };
