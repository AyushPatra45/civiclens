import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../widgets/admin_stat_card.dart';
import 'manage_politicians_screen.dart';
import 'manage_news_screen.dart';

/// Admin dashboard with content management
class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dashboard', style: Theme.of(context).textTheme.headlineMedium).animate().fadeIn(),
            const SizedBox(height: 4),
            Text('Manage app content and data', style: Theme.of(context).textTheme.bodyMedium).animate().fadeIn(delay: 100.ms),
            const SizedBox(height: 24),

            // Stats grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.2,
              children: const [
                AdminStatCard(title: 'Politicians', value: '543', icon: Icons.people_rounded, color: AppColors.primary, index: 0),
                AdminStatCard(title: 'News Articles', value: '1.2K', icon: Icons.article_rounded, color: AppColors.accent, index: 1),
                AdminStatCard(title: 'Fact Checks', value: '384', icon: Icons.fact_check_rounded, color: AppColors.verified, index: 2),
                AdminStatCard(title: 'Flagged', value: '27', icon: Icons.flag_rounded, color: AppColors.fake, index: 3),
              ],
            ),
            const SizedBox(height: 32),

            Text('Content Management', style: Theme.of(context).textTheme.headlineSmall).animate().fadeIn(delay: 400.ms),
            const SizedBox(height: 16),

            _buildAdminTile(context, 'Manage Politicians', 'Add, edit, or remove politician profiles', Icons.person_add_rounded, AppColors.primary,
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManagePoliticiansScreen()))),
            const SizedBox(height: 12),
            _buildAdminTile(context, 'Manage News', 'Add, edit, or flag news articles', Icons.newspaper_rounded, AppColors.accent,
              () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManageNewsScreen()))),
            const SizedBox(height: 12),
            _buildAdminTile(context, 'Manage Fake News Flags', 'Review and update flagged content', Icons.flag_rounded, AppColors.fake, () {}),
            const SizedBox(height: 12),
            _buildAdminTile(context, 'User Management', 'View and manage user accounts', Icons.manage_accounts_rounded, AppColors.info, () {}),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminTile(BuildContext context, String title, String subtitle, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.2)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: color, size: 26)),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ])),
            Icon(Icons.chevron_right_rounded, color: color),
          ],
        ),
      ),
    );
  }
}
