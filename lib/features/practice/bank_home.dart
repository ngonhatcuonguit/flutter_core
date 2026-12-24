import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../editor/editor.dart';
import 'practice.dart';

/// The bank is the root route on iOS. SpringBoard owns the Home Screen.
class BankHome extends StatefulWidget {
  const BankHome({super.key, this.needsRecovery = false});

  final bool needsRecovery;

  @override
  State<BankHome> createState() => _BankHomeState();
}

class _BankHomeState extends State<BankHome> {
  static const _channel = MethodChannel('training/shortcuts');

  @override
  void initState() {
    super.initState();
    _channel.setMethodCallHandler((call) async {
      if (call.method != 'edit') throw MissingPluginException();
      if (mounted) EditorPage.open(context);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final edit = await _channel.invokeMethod<bool>('ready');
      if (!mounted) return;
      if (widget.needsRecovery) {
        await showCupertinoDialog<void>(
          context: context,
          builder: (context) => CupertinoAlertDialog(
            title: const Text('設定を読み込めませんでした'),
            content: const Text('一時的にサンプルを表示しています。設定を保存するまで端末内のデータは保持されます。'),
            actions: [
              CupertinoDialogAction(
                onPressed: () => Navigator.pop(context),
                child: const Text('閉じる'),
              ),
            ],
          ),
        );
      }
      if (mounted && edit == true) EditorPage.open(context);
    });
  }

  @override
  void dispose() {
    _channel.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => practiceScreen(context);
}
