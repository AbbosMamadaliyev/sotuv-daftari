import 'package:flutter/material.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';

/// Layout of a first-launch step: an optional back button (steps 2 and 3),
/// a [title] with an optional [intro], scrolling [children], and the
/// [action] pinned at the bottom — above the keyboard when it is up.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    required this.title,
    required this.children,
    required this.action,
    this.intro,
    this.showBack = true,
    super.key,
  });

  final String title;
  final String? intro;
  final List<Widget> children;
  final Widget action;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: showBack ? AppBar() : null,
      body: SafeArea(
        top: !showBack,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.gutter,
                  showBack ? AppSpacing.s8 : AppSpacing.s48,
                  AppSpacing.gutter,
                  AppSpacing.s24,
                ),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  Semantics(
                    header: true,
                    child: Text(title, style: context.type.title1),
                  ),
                  if (intro != null) ...[
                    const SizedBox(height: AppSpacing.s8),
                    Text(
                      intro!,
                      style: context.type.callout.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.s24),
                  ...children,
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.gutter,
                AppSpacing.s8,
                AppSpacing.gutter,
                AppSpacing.s12,
              ),
              child: action,
            ),
          ],
        ),
      ),
    );
  }
}
