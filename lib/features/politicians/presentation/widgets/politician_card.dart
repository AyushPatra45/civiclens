import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../core/routes/app_router.dart';
import '../../data/models/politician_model.dart';

/// Politician card for list views
class PoliticianCard extends StatelessWidget {
  final PoliticianModel politician;
  final int index;

  const PoliticianCard({super.key, required this.politician, this.index = 0});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final partyColor = AppColors.getPartyColor(politician.party);

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRouter.politicianDetail, arguments: {'id': politician.id}),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: (isDark ? AppColors.darkDivider : AppColors.lightDivider).withValues(alpha: 0.5)),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 12, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 56, height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [partyColor, partyColor.withValues(alpha: 0.6)]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(Helpers.getInitials(politician.name), style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(width: 14),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(politician.name, style: Theme.of(context).textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: partyColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
                        child: Text(politician.party, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: partyColor)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('${politician.constituency}, ${politician.state}', style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Quick stats
                  Row(
                    children: [
                      _statChip(context, Icons.how_to_vote_rounded, '${politician.attendancePercentage.toInt()}%'),
                      const SizedBox(width: 8),
                      if (politician.hasCriminalCases)
                        _statChip(context, Icons.gavel_rounded, '${politician.criminalCases} cases', isWarning: true),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 22),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 350.ms, delay: (index * 80).ms).slideX(begin: 0.05, end: 0, duration: 350.ms, delay: (index * 80).ms);
  }

  Widget _statChip(BuildContext context, IconData icon, String text, {bool isWarning = false}) {
    final color = isWarning ? AppColors.fake : AppColors.verified;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 3),
          Text(text, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}
