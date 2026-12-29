import 'package:flutter/material.dart';

import 'game_card.dart';

/// 載入中的佔位卡片，形狀和真的卡片一樣。
class LoadingGrid extends StatefulWidget {
  const LoadingGrid({super.key, required this.gridDelegate, required this.padding});

  static const _count = 6;

  final SliverGridDelegate gridDelegate;
  final EdgeInsets padding;

  @override
  State<LoadingGrid> createState() => _LoadingGridState();
}

class _LoadingGridState extends State<LoadingGrid> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Widget _bar(double width, double height) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(height / 2)),
      );

  @override
  Widget build(BuildContext context) => Semantics(
        label: '載入中',
        child: FadeTransition(
          opacity: Tween(begin: 1.0, end: 0.5).animate(_pulse),
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            padding: widget.padding,
            gridDelegate: widget.gridDelegate,
            itemCount: LoadingGrid._count,
            itemBuilder: (_, index) => Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: const Color(0xFFE4E3F0), borderRadius: cardShape(index)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [_bar(88, 18), const SizedBox(height: 10), _bar(56, 18), const Spacer(), _bar(64, 14)],
              ),
            ),
          ),
        ),
      );
}

/// 空清單與錯誤共用的畫面。
class ListMessage extends StatelessWidget {
  const ListMessage({super.key, required this.icon, required this.title, this.hint, this.action, this.onAction});

  final IconData icon;
  final String title;
  final String? hint;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 64),
      child: Column(
        children: [
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: cardShape(0),
            ),
            child: Icon(icon, size: 56, color: scheme.primary),
          ),
          const SizedBox(height: 20),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          if (hint != null) ...[
            const SizedBox(height: 6),
            Text(hint!, textAlign: TextAlign.center, style: TextStyle(color: scheme.onSurfaceVariant)),
          ],
          if (action != null) ...[
            const SizedBox(height: 20),
            FilledButton(onPressed: onAction, child: Text(action!)),
          ],
        ],
      ),
    );
  }
}
