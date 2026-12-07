import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/features/quick_add/presentation/quick_add_sheet.dart';

/// The bottom bar around the four tabs (each keeps its own back stack) and
/// the centre "+" that opens quick add from anywhere in one tap (spec §5,
/// §6.1).
class ShellScreen extends StatelessWidget {
  const ShellScreen({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: shell,
    bottomNavigationBar: AppBottomBar(
      current: AppTab.values[shell.currentIndex],
      // Tapping the open tab again goes back to its first screen.
      onSelect: (tab) => shell.goBranch(
        tab.index,
        initialLocation: tab.index == shell.currentIndex,
      ),
      onAdd: () => openQuickAdd(context),
    ),
  );
}
