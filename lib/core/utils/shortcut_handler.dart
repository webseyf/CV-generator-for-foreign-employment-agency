import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class GlobalShortcutHandler extends StatelessWidget {
  final Widget child;
  final VoidCallback? onSave;
  final VoidCallback? onPrint;
  final VoidCallback? onGenerate;
  final VoidCallback? onSearch;

  const GlobalShortcutHandler({
    super.key,
    required this.child,
    this.onSave,
    this.onPrint,
    this.onGenerate,
    this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyS, control: true): () {
          if (onSave != null) onSave!();
        },
        const SingleActivator(LogicalKeyboardKey.keyP, control: true): () {
          if (onPrint != null) onPrint!();
        },
        const SingleActivator(LogicalKeyboardKey.keyG, control: true): () {
          if (onGenerate != null) onGenerate!();
        },
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): () {
          if (onSearch != null) onSearch!();
        },
      },
      child: child,
    );
  }
}
