// settings_screen.dart
// App preferences: theme, notifications, language, account and about.
// Every preference is persisted on the device through [SettingsModel].

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/state/auth_model.dart';
import '../../core/state/cart_model.dart';
import '../../core/state/favorites_model.dart';
import '../../core/state/orders_model.dart';
import '../../core/state/settings_model.dart';
import '../../core/theme/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const String appVersion = '1.0.0 (1)';

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final auth = context.watch<AuthModel>();
    final t = context.tr;

    return Scaffold(
      appBar: AppBar(title: Text(t('settings.title'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          _SectionTitle(t('settings.appearance')),
          _SettingsCard(
            children: [
              SwitchListTile.adaptive(
                value: settings.isDarkMode,
                onChanged: settings.setDarkMode,
                secondary: _TileIcon(Icons.dark_mode_outlined),
                title: Text(t('settings.darkMode')),
                subtitle: Text(
                  settings.isDarkMode
                      ? t('settings.darkModeOn')
                      : t('settings.darkModeOff'),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
              ),
              const _CardDivider(),
              SwitchListTile.adaptive(
                value: settings.notificationsEnabled,
                onChanged: settings.setNotifications,
                secondary: _TileIcon(Icons.notifications_active_outlined),
                title: Text(t('settings.notifications')),
                subtitle: Text(t('settings.notificationsSub')),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
              ),
              const _CardDivider(),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                leading: _TileIcon(Icons.translate_rounded),
                title: Text(t('settings.language')),
                subtitle: Text(t('settings.languageSub')),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      settings.language.label,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textMuted,
                    ),
                  ],
                ),
                onTap: () => _pickLanguage(context, settings),
              ),
            ],
          ),
          const SizedBox(height: 26),
          _SectionTitle(t('settings.account')),
          _SettingsCard(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                leading: _TileIcon(Icons.person_outline_rounded),
                title: Text(
                  auth.currentUser?.displayName ??
                      auth.currentUser?.email ??
                      t('profile.notSignedIn'),
                ),
                subtitle: Text(
                  auth.currentUser?.email ?? t('profile.notSignedIn'),
                ),
                trailing: Icon(
                  Icons.verified_user_outlined,
                  size: 18,
                  color: AppColors.textMuted,
                ),
              ),
              const _CardDivider(),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                leading: _TileIcon(Icons.logout_rounded, danger: true),
                title: Text(
                  t('profile.signOut'),
                  style: TextStyle(color: AppColors.danger),
                ),
                onTap: () => _signOut(context),
              ),
            ],
          ),
          const SizedBox(height: 26),
          _SectionTitle(t('settings.about')),
          _SettingsCard(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                leading: _TileIcon(Icons.info_outline_rounded),
                title: Text(t('settings.about')),
                subtitle: Text(t('settings.aboutSub')),
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted,
                ),
                onTap: () => _showAbout(context),
              ),
              const _CardDivider(),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                leading: _TileIcon(Icons.restart_alt_rounded),
                title: Text(t('settings.resetData')),
                subtitle: Text(t('settings.resetHint')),
                onTap: () => _confirmReset(context),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Center(
            child: Text(
              'TechZone · ${t('about.version')} $appVersion',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickLanguage(
    BuildContext context,
    SettingsModel settings,
  ) async {
    final selected = await showModalBottomSheet<AppLanguage>(
      context: context,
      builder:
          (sheetContext) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 12),
                for (final language in AppLanguage.values)
                  ListTile(
                    leading: Icon(
                      settings.language == language
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_unchecked_rounded,
                      color:
                          settings.language == language
                              ? AppColors.accent
                              : AppColors.textMuted,
                    ),
                    title: Text(language.label),
                    onTap: () => Navigator.pop(sheetContext, language),
                  ),
                const SizedBox(height: 8),
              ],
            ),
          ),
    );

    if (selected != null) await settings.setLanguage(selected);
  }

  Future<void> _signOut(BuildContext context) async {
    final auth = context.read<AuthModel>();
    final cart = context.read<CartModel>();
    final favorites = context.read<FavoritesModel>();
    final orders = context.read<OrdersModel>();
    final navigator = Navigator.of(context);

    await auth.signOut();
    cart.clear();
    favorites.clear();
    orders.clear();
    navigator.pushNamedAndRemoveUntil('/login', (route) => false);
  }

  Future<void> _confirmReset(BuildContext context) async {
    final t = context.tr;
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Text(t('settings.resetTitle')),
            content: Text(t('settings.resetBody')),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(t('common.cancel')),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.danger,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(t('common.reset')),
              ),
            ],
          ),
    );
    if (confirmed != true || !context.mounted) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await context.read<AuthModel>().signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
  }

  void _showAbout(BuildContext context) {
    final t = context.tr;
    showDialog<void>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.bolt_rounded,
                    size: 20,
                    color: AppColors.onAccent,
                  ),
                ),
                const SizedBox(width: 10),
                Text(t('about.title')),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t('about.body'), style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 14),
                Text(
                  '${t('about.version')}: $appVersion',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  t('about.builtWith'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  showLicensePage(
                    context: context,
                    applicationName: 'TechZone',
                    applicationVersion: appVersion,
                  );
                },
                child: const Text('Licences'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(t('common.close')),
              ),
            ],
          ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppColors.textMuted,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: AppColors.outline),
      ),
      child: Column(children: children),
    );
  }
}

class _CardDivider extends StatelessWidget {
  const _CardDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: AppColors.outline,
      indent: 60,
    );
  }
}

class _TileIcon extends StatelessWidget {
  const _TileIcon(this.icon, {this.danger = false});

  final IconData icon;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color:
            danger
                ? AppColors.danger.withValues(alpha: 0.12)
                : AppColors.accentSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        size: 19,
        color: danger ? AppColors.danger : AppColors.accent,
      ),
    );
  }
}
