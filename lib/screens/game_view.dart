import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../api.dart';
import '../hidden.dart';
import '../models/game.dart';
import '../widgets/report_sheet.dart';

/// 全螢幕網頁：沒有網址列，只有返回與檢舉。
/// 不加任何 JavaScript channel；SSL 錯誤沿用預設（取消載入）。
class GameViewScreen extends StatefulWidget {
  const GameViewScreen({super.key, required this.api, required this.game});

  final Api api;
  final Game game;

  @override
  State<GameViewScreen> createState() => _GameViewScreenState();
}

class _GameViewScreenState extends State<GameViewScreen> {
  late final WebViewController _web;
  bool _blocked = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: (request) => !request.isMainFrame || widget.game.allows(Uri.parse(request.url))
            ? NavigationDecision.navigate
            : NavigationDecision.prevent,
        // POST 導覽不會進上面的攔截，換頁後再查一次
        onUrlChange: (change) {
          final url = change.url;
          if (url == null || url == 'about:blank' || widget.game.allows(Uri.parse(url))) return;
          _web.loadRequest(Uri.parse('about:blank'));
          if (mounted) setState(() => _blocked = true);
        },
      ))
      ..loadRequest(widget.game.url);
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  Future<void> _report() async {
    final messenger = ScaffoldMessenger.of(context);
    final result = await showModalBottomSheet<(String, String)>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const ReportSheet(),
    );
    if (result == null) return;
    final ok = await widget.api.report(widget.game.id, result.$1, result.$2);
    messenger.showSnackBar(SnackBar(content: Text(ok ? '已收到檢舉' : '送出失敗，請稍後再試')));
  }

  Future<void> _hide() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('隱藏這個遊戲？'),
        content: const Text('清單不會再顯示它，可以從清單右上角全部取消。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('取消')),
          TextButton(onPressed: () => Navigator.pop(dialog, true), child: const Text('隱藏')),
        ],
      ),
    );
    if (confirmed != true) return;
    await HiddenGames.add(widget.game.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              if (_blocked)
                const Center(child: Text('這個遊戲想跳到別的網站，已經擋下。'))
              else
                WebViewWidget(controller: _web),
              Positioned(
                left: 4,
                top: 4,
                child: IconButton.filledTonal(
                  tooltip: '返回',
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Positioned(
                right: 4,
                top: 4,
                child: Row(
                  children: [
                    IconButton.filledTonal(tooltip: '隱藏', icon: const Icon(Icons.visibility_off), onPressed: _hide),
                    IconButton.filledTonal(tooltip: '檢舉', icon: const Icon(Icons.flag), onPressed: _report),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}
