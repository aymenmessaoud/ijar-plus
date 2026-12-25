import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import '../themes/app_colors.dart';

/// Application settings screen wired to LocaleProvider for live AR/FR/EN switching.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _messagesAlerts = true;

  @override
  Widget build(BuildContext context) {
    final localeProvider = context.watch<LocaleProvider>();
    final currentLang = localeProvider.langCode;

    return Scaffold(
      backgroundColor: AppColors.beigeLight,
      appBar: AppBar(
        title: Text(localeProvider.tr('settings_title')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionCard(
            title: localeProvider.tr('lang_and_ui'),
            children: [
              ListTile(
                title: const Text('العربية (الافتراضية)'),
                trailing: currentLang == 'ar'
                    ? const Icon(Icons.check_circle, color: AppColors.navy)
                    : const Icon(Icons.circle_outlined, color: AppColors.grayMedium),
                onTap: () => localeProvider.setLocale('ar'),
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('Français'),
                trailing: currentLang == 'fr'
                    ? const Icon(Icons.check_circle, color: AppColors.navy)
                    : const Icon(Icons.circle_outlined, color: AppColors.grayMedium),
                onTap: () => localeProvider.setLocale('fr'),
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('English'),
                trailing: currentLang == 'en'
                    ? const Icon(Icons.check_circle, color: AppColors.navy)
                    : const Icon(Icons.circle_outlined, color: AppColors.grayMedium),
                onTap: () => localeProvider.setLocale('en'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _buildSectionCard(
            title: localeProvider.tr('notifications_section'),
            children: [
              SwitchListTile(
                title: Text(localeProvider.tr('new_bechar_alerts')),
                value: _notificationsEnabled,
                activeTrackColor: AppColors.navy,
                onChanged: (val) => setState(() => _notificationsEnabled = val),
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: Text(localeProvider.tr('messages_booking_alerts')),
                value: _messagesAlerts,
                activeTrackColor: AppColors.navy,
                onChanged: (val) => setState(() => _messagesAlerts = val),
              ),
            ],
          ),
          const SizedBox(height: 16),

          _buildSectionCard(
            title: localeProvider.tr('about_app'),
            children: [
              ListTile(
                title: Text(localeProvider.tr('geo_scope')),
                trailing: Text(
                  localeProvider.tr('bechar_08'),
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                title: Text(localeProvider.tr('app_version')),
                trailing: const Text('2.0.0', style: TextStyle(color: AppColors.textSecondary)),
              ),
              const Divider(height: 1),
              ListTile(
                title: Text(localeProvider.tr('license_privacy')),
                trailing: const Icon(Icons.chevron_left),
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: localeProvider.tr('app_title'),
                    applicationVersion: '2.0.0',
                    applicationLegalese: localeProvider.tr('bechar_08'),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({required String title, required List<Widget> children}) {
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: AppColors.navy,
                ),
              ),
            ),
            const Divider(height: 1),
            ...children,
          ],
        ),
      ),
    );
  }
}
