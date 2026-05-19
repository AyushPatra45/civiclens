import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';


/// Circular trust score gauge widget
class TrustScoreGauge extends StatelessWidget {
  final double score;
  final double size;

  const TrustScoreGauge({super.key, required this.score, this.size = 140});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.getTrustScoreColor(score);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: score),
      duration: const Duration(milliseconds: 1500),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return SizedBox(
          width: size, height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: size, height: size,
                child: CircularProgressIndicator(
                  value: value / 100,
                  strokeWidth: 10,
                  backgroundColor: color.withValues(alpha: 0.15),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  strokeCap: StrokeCap.round,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('${value.toInt()}', style: TextStyle(fontSize: size * 0.28, fontWeight: FontWeight.w800, color: color)),
                  Text('Trust Score', style: TextStyle(fontSize: size * 0.09, color: Theme.of(context).textTheme.bodySmall?.color)),
                ],
              ),
            ],
          ),
        ).animate().scale(begin: const Offset(0.5, 0.5), end: const Offset(1, 1), duration: 600.ms, curve: Curves.elasticOut);
      },
    );
  }
}

/// Analysis result card for verification details
class AnalysisCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;
  final Color? color;
  final int index;

  const AnalysisCard({super.key, required this.icon, required this.title, required this.content, this.color, this.index = 0});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = color ?? AppColors.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardColor.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: cardColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: 20, color: cardColor),
              ),
              const SizedBox(width: 12),
              Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 12),
          Text(content, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5)),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms, delay: (index * 100).ms).slideX(begin: 0.05, end: 0, duration: 400.ms, delay: (index * 100).ms);
  }
}
