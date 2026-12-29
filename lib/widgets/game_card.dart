import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/game.dart';
import '../theme.dart';

const _big = Radius.circular(44);
const _small = Radius.circular(20);

/// 四種不對稱圓角，照格子順序輪流用。
const _shapes = [
  BorderRadius.only(topLeft: _small, topRight: _big, bottomLeft: _small, bottomRight: _small),
  BorderRadius.only(topLeft: _small, topRight: _small, bottomLeft: _small, bottomRight: _big),
  BorderRadius.only(topLeft: _small, topRight: _small, bottomLeft: _big, bottomRight: _small),
  BorderRadius.only(topLeft: _big, topRight: _small, bottomLeft: _small, bottomRight: _small),
];

BorderRadius cardShape(int index) => _shapes[index % _shapes.length];

class GameCard extends StatefulWidget {
  const GameCard({
    super.key,
    required this.game,
    required this.colors,
    required this.shape,
    required this.onTap,
    required this.onDetails,
  });

  /// 字體放大時的上限，格子高度也用同一個倍率。
  static const maxTextScale = 1.3;
  static const height = 176.0;

  final Game game;
  final CardColors colors;
  final BorderRadius shape;
  final VoidCallback onTap;
  final VoidCallback onDetails;

  @override
  State<GameCard> createState() => _GameCardState();
}

class _GameCardState extends State<GameCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: GameCard.maxTextScale,
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1,
        duration: const Duration(milliseconds: 120),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: widget.shape,
            boxShadow: [
              BoxShadow(color: widget.colors.deep.withAlpha(80), blurRadius: 16, offset: const Offset(0, 8)),
            ],
          ),
          child: Material(
            clipBehavior: Clip.antiAlias,
            borderRadius: widget.shape,
            child: Ink(
              decoration: BoxDecoration(gradient: widget.colors.gradient),
              child: InkWell(
                onTap: widget.onTap,
                onLongPress: widget.onDetails,
                onHighlightChanged: (value) => setState(() => _pressed = value),
                child: LayoutBuilder(
                  builder: (context, box) => Stack(
                    children: [
                      Positioned.fill(child: _Art(game: game)),
                      Positioned(
                        left: 16,
                        top: 18,
                        width: box.maxWidth * 0.74,
                        child: _Title(game.title),
                      ),
                      Positioned(left: 14, bottom: 14, child: _Tag('${game.category}・${game.age}')),
                      Positioned(
                        right: 0,
                        bottom: 2,
                        child: IconButton(
                          tooltip: '遊戲介紹',
                          onPressed: widget.onDetails,
                          icon: const DecoratedBox(
                            decoration: BoxDecoration(color: Color(0x59000000), shape: BoxShape.circle),
                            child: Padding(
                              padding: EdgeInsets.all(3),
                              child: Icon(Icons.info_outline_rounded, size: 18, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 標題：最多三行，太長或英文單字放不下就縮小字級。
class _Title extends StatelessWidget {
  const _Title(this.text);

  static const _sizes = [23.0, 21.0, 19.0, 17.0, 15.0, 13.0];
  static const _maxLines = 3;
  static final _latinWord = RegExp(r'[!-~]+');

  final String text;

  bool _fits(TextStyle style, double width, TextScaler scaler) {
    final painter = TextPainter(textDirection: TextDirection.ltr, textScaler: scaler, maxLines: _maxLines);
    try {
      painter
        ..text = TextSpan(text: text, style: style)
        ..layout(maxWidth: width);
      if (painter.didExceedMaxLines) return false;
      for (final word in _latinWord.allMatches(text)) {
        painter
          ..text = TextSpan(text: word[0], style: style)
          ..layout();
        if (painter.width > width) return false;
      }
      return true;
    } finally {
      painter.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style.copyWith(
      color: Colors.white,
      fontWeight: FontWeight.w900,
      height: 1.2,
      letterSpacing: 0,
      shadows: const [Shadow(color: Color(0x73000000), blurRadius: 6, offset: Offset(0, 1))],
    );
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final size = _sizes.firstWhere(
          (size) => _fits(base.copyWith(fontSize: size), box.maxWidth, scaler),
          orElse: () => _sizes.last,
        );
        return Text(
          text,
          maxLines: _maxLines,
          overflow: TextOverflow.ellipsis,
          style: base.copyWith(fontSize: size),
        );
      },
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(color: const Color(0x59000000), borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          child: Text(
            text,
            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ),
      );
}

/// 右側圖像：有自己的封面就淡入漸層，沒有就畫分類圖示。
class _Art extends StatelessWidget {
  const _Art({required this.game});

  static const _coverWidth = 0.74;

  final Game game;

  @override
  Widget build(BuildContext context) {
    final drawn = _DrawnArt(icon: categoryIcon(game.category));
    if (!game.hasOwnCover) return drawn;
    return LayoutBuilder(
      builder: (context, box) => Image.network(
        game.cover.toString(),
        cacheHeight: (box.maxHeight * MediaQuery.devicePixelRatioOf(context)).round(),
        excludeFromSemantics: true,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => drawn,
        frameBuilder: (_, child, frame, sync) => Align(
          alignment: Alignment.centerRight,
          child: AnimatedOpacity(
            opacity: sync || frame != null ? 1 : 0,
            duration: const Duration(milliseconds: 250),
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (rect) => const LinearGradient(
                colors: [Colors.transparent, Colors.black],
                stops: [0.08, 0.85],
              ).createShader(rect),
              child: SizedBox(width: box.maxWidth * _coverWidth, height: box.maxHeight, child: child),
            ),
          ),
        ),
      ),
    );
  }
}

class _DrawnArt extends StatelessWidget {
  const _DrawnArt({required this.icon});

  final IconData icon;

  Widget _circle(double size, int alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: Colors.white.withAlpha(alpha), shape: BoxShape.circle),
      );

  @override
  Widget build(BuildContext context) => Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(right: -44, bottom: -40, child: _circle(156, 40)),
          Positioned(right: 10, top: 16, child: _circle(16, 60)),
          Positioned(
            right: -10,
            bottom: 8,
            child: Transform.rotate(
              angle: -math.pi / 12,
              child: Icon(icon, size: 76, color: Colors.white.withAlpha(215)),
            ),
          ),
        ],
      );
}
