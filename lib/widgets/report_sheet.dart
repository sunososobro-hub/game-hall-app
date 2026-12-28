import 'package:flutter/material.dart';

import '../config.dart';

/// 回傳 (原因, 說明)；取消回傳 null。
class ReportSheet extends StatefulWidget {
  const ReportSheet({super.key});

  @override
  State<ReportSheet> createState() => _ReportSheetState();
}

class _ReportSheetState extends State<ReportSheet> {
  final _detail = TextEditingController();
  String _reason = reportReasons.first;

  @override
  void dispose() {
    _detail.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('檢舉這款遊戲'),
              Wrap(
                spacing: 8,
                children: [
                  for (final reason in reportReasons)
                    ChoiceChip(
                      label: Text(reason),
                      selected: _reason == reason,
                      onSelected: (_) => setState(() => _reason = reason),
                    ),
                ],
              ),
              TextField(
                controller: _detail,
                maxLength: maxReportDetail,
                decoration: const InputDecoration(labelText: '補充說明（可不填）'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, (_reason, _detail.text)),
                child: const Text('送出'),
              ),
            ],
          ),
        ),
      );
}
