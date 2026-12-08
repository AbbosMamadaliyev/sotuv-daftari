import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sotuv_daftari/data/platform/device_files.dart';
import 'package:sotuv_daftari/design_system/design_system.dart';
import 'package:sotuv_daftari/l10n/gen/app_localizations.dart';

/// About the app (spec §5.10): name, version, what it does and that the
/// records stay on the phone; the open-source licenses (fonts included).
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<String?> _version = _readVersion();

  Future<String?> _readVersion() async {
    try {
      return await context.read<DeviceFiles>().appVersion();
    } on Object catch (error) {
      debugPrint('[about] version: $error');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = context.colors;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        children: [
          ScreenHeader(l10n.settingsAbout),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.appTitle, style: context.type.title2),
                FutureBuilder<String?>(
                  future: _version,
                  builder: (context, snapshot) {
                    final version = snapshot.data;
                    // Same height before and after, so nothing jumps.
                    return Text(
                      version == null
                          ? ''
                          : l10n.aboutVersion(displayVersion(version)),
                      style: context.type.callout.copyWith(
                        color: c.textSecondary,
                      ),
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.s16),
                Text(l10n.onboardingTagline, style: context.type.body),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  l10n.aboutOffline,
                  style: context.type.callout.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          AppListRow(
            icon: AppIcons.note,
            label: l10n.aboutLicenses,
            divider: false,
            onTap: () => showLicensePage(
              context: context,
              applicationName: l10n.appTitle,
            ),
          ),
          const SizedBox(height: AppSpacing.s32),
        ],
      ),
    );
  }
}

/// "1.0.0+7" (pubspec style) as people read it: "1.0.0 (7)".
String displayVersion(String version) {
  final plus = version.indexOf('+');
  if (plus < 0) return version;
  return '${version.substring(0, plus)} (${version.substring(plus + 1)})';
}
