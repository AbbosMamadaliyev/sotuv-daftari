import 'package:flutter/material.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// The privacy policy as plain text (spec §5.10, §12). The same words are
/// hosted for the store listings' privacy URL (Phase 11.4).
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sections = [
      (l10n.privacyDataTitle, l10n.privacyDataBody),
      (l10n.privacyNoCollectTitle, l10n.privacyNoCollectBody),
      (l10n.privacyBackupTitle, l10n.privacyBackupBody),
      (l10n.privacyRemindersTitle, l10n.privacyRemindersBody),
      (l10n.privacyDeleteTitle, l10n.privacyDeleteBody),
    ];
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        children: [
          ScreenHeader(l10n.settingsPrivacy),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.gutter,
              0,
              AppSpacing.gutter,
              AppSpacing.s32,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.privacyIntro, style: context.type.body),
                for (final (title, body) in sections) ...[
                  const SizedBox(height: AppSpacing.s24),
                  Semantics(
                    header: true,
                    child: Text(title, style: context.type.headline),
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  Text(body, style: context.type.body),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
