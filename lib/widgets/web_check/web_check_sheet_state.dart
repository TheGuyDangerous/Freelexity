import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'web_check_page.dart';
import 'web_check_sheet.dart';
import 'web_check_stopped.dart';

class WebCheckSheetState extends State<WebCheckSheet> {
  static const Duration _successTime = Duration(milliseconds: 1100);

  late final Timer _timer;
  bool _isLooking = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 300), (_) => _look());
  }

  Future<void> _look() async {
    if (_isLooking || widget.check.isSolved) return;
    _isLooking = true;
    await widget.check.look();
    _isLooking = false;
    if (!widget.check.isSolved || !mounted) return;

    unawaited(HapticFeedback.lightImpact());
    await Future<void>.delayed(_successTime);
    if (mounted) _close();
  }

  void _close() {
    if (ModalRoute.of(context)?.isCurrent ?? false) Navigator.of(context).pop();
  }

  void _openInBrowser() {
    widget.onOpenInBrowser(widget.check.original);
    _close();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isStill = MediaQuery.disableAnimationsOf(context);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: AnimatedSize(
        duration: Duration(milliseconds: isStill ? 0 : 300),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: ListenableBuilder(
          listenable: widget.check,
          builder: (context, _) => widget.check.isStopped
              ? WebCheckStopped(
                  texts: widget.texts,
                  onOpenInBrowser: _openInBrowser,
                  onTryLater: _close,
                )
              : WebCheckPage(
                  check: widget.check,
                  page: widget.page,
                  texts: widget.texts,
                  onCancel: _close,
                ),
        ),
      ),
    );
  }
}
