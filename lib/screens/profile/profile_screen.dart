// profile_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/state/auth_model.dart';
import '../../core/state/cart_model.dart';
import '../../core/state/favorites_model.dart';
import '../../core/state/orders_model.dart';
import '../../core/theme/app_colors.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final authModel = context.watch<AuthModel>();
    final user = authModel.currentUser;
    final t = context.tr;

    return Scaffold(
      appBar: AppBar(
        title: Text(t('profile.title')),
        actions: [
          IconButton(
            tooltip: t('profile.settings'),
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body:
          user == null
              ? _buildNotSignedIn(context)
              : _buildSignedIn(context, user, authModel),
    );
  }

  Widget _buildNotSignedIn(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person_outline_rounded,
              size: 40,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            context.tr('profile.notSignedIn'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: () => Navigator.pushNamed(context, '/login'),
            child: Text(context.tr('auth.signIn')),
          ),
        ],
      ),
    );
  }

  Widget _buildSignedIn(
    BuildContext context,
    AppUser user,
    AuthModel authModel,
  ) {
    final t = context.tr;
    final text = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Identity card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: AppColors.outline),
            ),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.accent,
                        Color.lerp(
                          AppColors.accent,
                          AppColors.secondary,
                          0.55,
                        )!,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _initials(user.displayName ?? user.email),
                    style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onAccent,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.displayName ?? t('profile.noName'),
                        style: text.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(user.email, style: text.bodyMedium),
                      const SizedBox(height: 6),
                      Text(
                        '${t('profile.memberSince')} '
                        '${_fmtDate(user.metadata.creationTime ?? user.createdAt)}',
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          _sectionTitle(t('profile.account'), context),
          _group(context, [
            _tile(
              context,
              icon: Icons.edit_outlined,
              label: t('profile.edit'),
              onTap: () {
                showDialog<void>(
                  context: context,
                  builder:
                      (_) => _EditNameDialog(
                        initialName: user.displayName ?? '',
                      ),
                );
              },
            ),
            _tile(
              context,
              icon: Icons.receipt_long_outlined,
              label: t('profile.orders'),
              onTap: () => Navigator.pushNamed(context, '/orders'),
            ),
            _tile(
              context,
              icon: Icons.favorite_border_rounded,
              label: t('profile.favorites'),
              onTap: () => Navigator.pushNamed(context, '/favorites'),
            ),
            _tile(
              context,
              icon: Icons.settings_outlined,
              label: t('profile.settings'),
              onTap: () => Navigator.pushNamed(context, '/settings'),
            ),
          ]),
          const SizedBox(height: 22),
          _sectionTitle(t('profile.security'), context),
          _group(context, [
            _tile(
              context,
              icon: Icons.lock_reset_rounded,
              label: t('profile.resetPassword'),
              onTap: () async {
                final messenger = ScaffoldMessenger.of(context);
                try {
                  await authModel.sendPasswordResetEmail(user.email);
                } on AuthException catch (e) {
                  messenger.showSnackBar(SnackBar(content: Text(e.message)));
                }
              },
            ),
          ]),
          const SizedBox(height: 26),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                final cart = context.read<CartModel>();
                final favorites = context.read<FavoritesModel>();
                final orders = context.read<OrdersModel>();
                final navigator = Navigator.of(context);

                await authModel.signOut();
                cart.clear();
                favorites.clear();
                orders.clear();
                navigator.pushNamedAndRemoveUntil('/login', (route) => false);
              },
              icon: Icon(Icons.logout_rounded, color: AppColors.danger, size: 20),
              label: Text(
                t('profile.signOut'),
                style: TextStyle(color: AppColors.danger),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: AppColors.danger.withValues(alpha: 0.45),
                ),
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: AppColors.textMuted,
          letterSpacing: 1.1,
        ),
      ),
    );
  }

  Widget _group(BuildContext context, List<Widget> children) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        rows.add(
          Divider(height: 1, thickness: 1, color: AppColors.outline, indent: 58),
        );
      }
      rows.add(children[i]);
    }
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: AppColors.outline),
      ),
      child: Column(children: rows),
    );
  }

  Widget _tile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.accentSoft,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 19, color: AppColors.accent),
      ),
      title: Text(label),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textMuted,
      ),
      onTap: onTap,
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  String _fmtDate(DateTime d) => '${d.day}/${d.month}/${d.year}';
}

class _EditNameDialog extends StatefulWidget {
  const _EditNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _ctrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _ctrl.text.trim();
    if (name.isEmpty) return;

    final authModel = context.read<AuthModel>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _saving = true);
    try {
      await authModel.updateProfile(fullName: name);
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Profile updated.')),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Failed to update profile: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.tr('profile.editTitle')),
      content: TextField(
        controller: _ctrl,
        enabled: !_saving,
        decoration: InputDecoration(hintText: context.tr('auth.fullName')),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(context.tr('common.cancel')),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _save,
          child:
              _saving
                  ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.onAccent,
                    ),
                  )
                  : Text(context.tr('common.save')),
        ),
      ],
    );
  }
}
