import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/routes/app_router.dart';
import '../../../../core/utils/helpers.dart';
import '../providers/auth_provider.dart';

/// User profile screen with settings and account management
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Gradient header
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 16,
                bottom: 32,
                left: 24,
                right: 24,
              ),
              decoration: const BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Spacer(),
                      const Text('Profile', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                      const Spacer(),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 24),
                  userAsync.when(
                    data: (user) => Column(
                      children: [
                        CircleAvatar(
                          radius: 48,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          child: Text(
                            user != null ? Helpers.getInitials(user.displayName) : '?',
                            style: const TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(user?.displayName ?? 'User', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(user?.email ?? '', style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 14)),
                        if (user?.isAdmin == true) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(12)),
                            child: const Text('Admin', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ],
                    ),
                    loading: () => const CircularProgressIndicator(color: Colors.white),
                    error: (_, _) => const Text('Error loading profile', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms),
          ),

          // Menu items
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 8),
                _buildSection(context, 'Account', [
                  _buildMenuItem(context, Icons.bookmark_rounded, 'Bookmarks', 'Saved articles', () => Navigator.pushNamed(context, AppRouter.bookmarks)),
                  _buildMenuItem(context, Icons.history_rounded, 'Fact-Check History', 'Your verifications', () {
                    _showInfoDialog(context, 'Fact-Check History', 'Your previous AI fact-check results will appear here. Go to the Verify tab to check any news headline.');
                  }),
                  _buildMenuItem(context, Icons.notifications_outlined, 'Notifications', 'Manage alerts', () {
                    _showInfoDialog(context, 'Notifications', 'Push notifications for breaking news and fact-check alerts are coming soon. Stay tuned!');
                  }),
                ]),
                const SizedBox(height: 16),
                _buildSection(context, 'Preferences', [
                  _buildMenuItem(
                    context, Icons.palette_outlined, 'Appearance',
                    themeMode == ThemeMode.dark ? 'Dark Mode' : themeMode == ThemeMode.light ? 'Light Mode' : 'System',
                    () => _showThemeDialog(context, ref),
                  ),
                  _buildMenuItem(context, Icons.language_rounded, 'Language', 'English', () {
                    _showInfoDialog(context, 'Language', 'Currently only English is supported. Hindi and regional languages will be available soon.');
                  }),
                ]),
                const SizedBox(height: 16),
                userAsync.maybeWhen(
                  data: (user) => user?.isAdmin == true
                      ? Column(children: [
                          _buildSection(context, 'Admin', [
                            _buildMenuItem(context, Icons.admin_panel_settings_rounded, 'Admin Panel', 'Manage content', () => Navigator.pushNamed(context, AppRouter.admin)),
                          ]),
                          const SizedBox(height: 16),
                        ])
                      : const SizedBox.shrink(),
                  orElse: () => const SizedBox.shrink(),
                ),
                _buildSection(context, 'About', [
                  _buildMenuItem(context, Icons.info_outline_rounded, 'About CivicLens', 'v1.0.0', () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'CivicLens',
                      applicationVersion: '1.0.0',
                      applicationLegalese: '© 2024 CivicLens. AI-powered political transparency platform.\nData sourced from ADR, PRS Legislative Research, and ECI.',
                    );
                  }),
                  _buildMenuItem(context, Icons.privacy_tip_outlined, 'Privacy Policy', '', () {
                    _showInfoDialog(context, 'Privacy Policy', 'CivicLens collects minimal user data for authentication only. We do not sell or share your personal information. News and politician data is sourced from publicly available government databases.');
                  }),
                  _buildMenuItem(context, Icons.description_outlined, 'Terms of Service', '', () {
                    _showInfoDialog(context, 'Terms of Service', 'By using CivicLens, you agree to use it for informational purposes only. The AI fact-checker provides analysis, not legal advice. All politician data is based on publicly available records.');
                  }),
                ]),
                const SizedBox(height: 24),
                // Logout button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await ref.read(authNotifierProvider.notifier).signOut();
                      if (context.mounted) Navigator.of(context).pushReplacementNamed(AppRouter.login);
                    },
                    icon: const Icon(Icons.logout_rounded, color: AppColors.fake),
                    label: const Text('Sign Out', style: TextStyle(color: AppColors.fake)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.fake),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  void _showInfoDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message, style: const TextStyle(height: 1.5)),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }

  void _showThemeDialog(BuildContext context, WidgetRef ref) {
    final currentMode = ref.read(themeModeProvider);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Appearance'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: Icon(Icons.dark_mode, color: currentMode == ThemeMode.dark ? AppColors.primary : null),
            title: const Text('Dark Mode'),
            trailing: currentMode == ThemeMode.dark ? const Icon(Icons.check, color: AppColors.primary) : null,
            onTap: () { ref.read(themeModeProvider.notifier).setMode(ThemeMode.dark); Navigator.pop(ctx); },
          ),
          ListTile(
            leading: Icon(Icons.light_mode, color: currentMode == ThemeMode.light ? AppColors.primary : null),
            title: const Text('Light Mode'),
            trailing: currentMode == ThemeMode.light ? const Icon(Icons.check, color: AppColors.primary) : null,
            onTap: () { ref.read(themeModeProvider.notifier).setMode(ThemeMode.light); Navigator.pop(ctx); },
          ),
          ListTile(
            leading: Icon(Icons.settings_brightness, color: currentMode == ThemeMode.system ? AppColors.primary : null),
            title: const Text('System Default'),
            trailing: currentMode == ThemeMode.system ? const Icon(Icons.check, color: AppColors.primary) : null,
            onTap: () { ref.read(themeModeProvider.notifier).setMode(ThemeMode.system); Navigator.pop(ctx); },
          ),
        ]),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(letterSpacing: 1)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.3)),
          ),
          child: Column(children: items),
        ),
      ],
    );
  }

  Widget _buildMenuItem(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, size: 20, color: AppColors.primary),
      ),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: subtitle.isNotEmpty ? Text(subtitle, style: Theme.of(context).textTheme.bodySmall) : null,
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
