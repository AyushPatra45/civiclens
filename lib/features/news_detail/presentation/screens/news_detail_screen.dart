import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../home/presentation/providers/home_provider.dart';
import '../../../../core/routes/app_router.dart';


/// Full news article detail screen
class NewsDetailScreen extends ConsumerWidget {
  final String newsId;
  const NewsDetailScreen({super.key, required this.newsId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final newsAsync = ref.watch(newsDetailProvider(newsId));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: newsAsync.when(
        data: (news) {
          if (news == null) return const AppErrorWidget(title: 'Article not found', useScaffold: true);
          return CustomScrollView(
            slivers: [
              // ─── Hero Image ───
              SliverToBoxAdapter(
                child: Stack(
                  children: [
                    if (news.imageUrl != null && news.imageUrl!.isNotEmpty)
                      CachedNetworkImage(
                        imageUrl: news.imageUrl!,
                        height: 360, width: double.infinity, fit: BoxFit.cover,
                        placeholder: (_, _) => Container(
                          height: 360,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft, end: Alignment.bottomRight,
                              colors: [AppColors.primary.withValues(alpha: 0.3), AppColors.accent.withValues(alpha: 0.2)],
                            ),
                          ),
                          child: const Center(child: CircularProgressIndicator(color: Colors.white70, strokeWidth: 2)),
                        ),
                        errorWidget: (_, _, _) => Container(
                          height: 360,
                          decoration: BoxDecoration(gradient: AppColors.primaryGradient),
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.newspaper_rounded, size: 64, color: Colors.white.withValues(alpha: 0.5)),
                                const SizedBox(height: 8),
                                Text(news.source, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14)),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      Container(
                        height: 260,
                        decoration: BoxDecoration(gradient: AppColors.primaryGradient),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.newspaper_rounded, size: 64, color: Colors.white.withValues(alpha: 0.5)),
                              const SizedBox(height: 8),
                              Text(news.source, style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14)),
                            ],
                          ),
                        ),
                      ),
                    // Gradient overlay for readability
                    Positioned(bottom: 0, left: 0, right: 0,
                      child: Container(
                        height: 160,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter, end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              (isDark ? AppColors.darkBackground : AppColors.lightBackground).withValues(alpha: 0.6),
                              isDark ? AppColors.darkBackground : AppColors.lightBackground,
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Top bar: back + actions
                    Positioned(top: MediaQuery.of(context).padding.top + 8, left: 8, right: 8,
                      child: Row(children: [
                        _circleButton(Icons.arrow_back_ios_new_rounded, () => Navigator.pop(context)),
                        const Spacer(),
                        _circleButton(Icons.bookmark_border_rounded, () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Bookmark feature coming soon!'), duration: Duration(seconds: 1)),
                          );
                        }),
                        const SizedBox(width: 8),
                        // ignore: deprecated_member_use
                        _circleButton(Icons.share_rounded, () => Share.share('${news.title}\n\nRead more on CivicLens')),
                      ])),
                    // Verification badge on image
                    if (news.isVerified || news.isFake)
                      Positioned(bottom: 24, left: 20,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: news.isFake ? AppColors.fake : AppColors.verified,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(color: (news.isFake ? AppColors.fake : AppColors.verified).withValues(alpha: 0.4), blurRadius: 8)],
                          ),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(news.isFake ? Icons.dangerous_rounded : Icons.verified_rounded, size: 16, color: Colors.white),
                            const SizedBox(width: 5),
                            Text(news.isFake ? 'Fake News' : 'AI Verified', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                          ]),
                        ),
                      ),
                  ],
                ),
              ),

              // ─── Article Content ───
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList(delegate: SliverChildListDelegate([
                  const SizedBox(height: 4),

                  // Category & date row
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(news.category, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary)),
                    ),
                    const Spacer(),
                    Icon(Icons.calendar_today_rounded, size: 14, color: Theme.of(context).textTheme.bodySmall?.color),
                    const SizedBox(width: 4),
                    Text(Helpers.formatDate(news.publishedAt), style: Theme.of(context).textTheme.bodySmall),
                  ]).animate().fadeIn(duration: 300.ms),

                  const SizedBox(height: 16),

                  // Title
                  Text(
                    news.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800, height: 1.3, letterSpacing: -0.3,
                    ),
                  ).animate().fadeIn(delay: 100.ms),

                  const SizedBox(height: 16),

                  // Source & author card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkCard : AppColors.lightCard,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: (isDark ? AppColors.darkDivider : AppColors.lightDivider).withValues(alpha: 0.5)),
                    ),
                    child: Row(children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.newspaper_rounded, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(news.source, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text('By ${news.author}', style: Theme.of(context).textTheme.bodySmall, overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                      Text(Helpers.timeAgo(news.publishedAt), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.primary)),
                    ]),
                  ).animate().fadeIn(delay: 200.ms),

                  const SizedBox(height: 20),

                  // Trust score bar
                  if (news.trustScore != null) ...[
                    _buildTrustBar(context, news.trustScore!),
                    const SizedBox(height: 20),
                  ],

                  // AI Summary card
                  if (news.aiSummary != null) ...[
                    _buildInfoCard(context, 'AI-Generated Summary', Icons.auto_awesome_rounded, news.aiSummary!, AppColors.primary),
                    const SizedBox(height: 16),
                  ],

                  // Fact check card
                  if (news.factCheckSummary != null) ...[
                    _buildInfoCard(context, 'Fact-Check Result', Icons.fact_check_rounded, news.factCheckSummary!, news.isFake ? AppColors.fake : AppColors.verified),
                    const SizedBox(height: 16),
                  ],

                  // "Verify with AI" button — navigates to verification tab
                  if (news.trustScore == null && news.aiSummary == null) ...[
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 12, offset: const Offset(0, 4))],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: () {
                          // Navigate to the Verification tab (index 1) with the article title pre-filled
                          Navigator.pushNamed(
                            context,
                            AppRouter.main,
                            arguments: {'tab': 1, 'verifyText': news.title},
                          );
                        },
                        icon: const Icon(Icons.auto_awesome_rounded, color: Colors.white),
                        label: const Text('Verify this Article with AI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                    ).animate().fadeIn(delay: 300.ms).shimmer(delay: 800.ms, duration: 1500.ms, color: Colors.white.withValues(alpha: 0.2)),
                    const SizedBox(height: 20),
                  ],

                  // Divider
                  Divider(height: 1, color: isDark ? AppColors.darkDivider : AppColors.lightDivider),
                  const SizedBox(height: 20),

                  // Article content
                  Text(
                    _cleanContent(news.content.isNotEmpty ? news.content : news.description),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.9, fontSize: 16, letterSpacing: 0.1),
                  ).animate().fadeIn(delay: 300.ms),

                  const SizedBox(height: 24),

                  // "Read Full Article" button
                  if (news.sourceUrl != null && news.sourceUrl!.isNotEmpty) ...[
                    OutlinedButton.icon(
                      onPressed: () => _openUrl(news.sourceUrl!),
                      icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      label: const Text('Read Full Article on Source Website'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.5)),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  const SizedBox(height: 80),
                ])),
              ),
            ],
          );
        },
        loading: () => const LoadingWidget(message: 'Loading article...', useScaffold: true),
        error: (e, _) => AppErrorWidget(message: e.toString(), useScaffold: true),
      ),
    );
  }

  /// Clean up NewsAPI truncated content
  String _cleanContent(String content) {
    // Remove "[+1234 chars]" suffix
    content = content.replaceAll(RegExp(r'\s*\[\+\d+ chars\]'), '');
    // Replace escaped newlines
    content = content.replaceAll('\\n', '\n');
    content = content.replaceAll('\\r', '');
    // Fix double spaces
    content = content.replaceAll(RegExp(r'  +'), ' ');
    return content.trim();
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Widget _circleButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  Widget _buildTrustBar(BuildContext context, double score) {
    final color = AppColors.getTrustScoreColor(score);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(children: [
        Container(
          width: 48, height: 48,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text('${score.toInt()}', style: TextStyle(fontWeight: FontWeight.w900, color: color, fontSize: 18)),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Trust Score', style: TextStyle(fontWeight: FontWeight.w700, color: color, fontSize: 14)),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(value: score / 100, backgroundColor: color.withValues(alpha: 0.15), valueColor: AlwaysStoppedAnimation(color), minHeight: 8),
          ),
        ])),
      ]),
    ).animate().fadeIn(delay: 250.ms);
  }

  Widget _buildInfoCard(BuildContext context, String title, IconData icon, String content, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: color, fontSize: 14)),
        ]),
        const SizedBox(height: 10),
        Text(content, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.6)),
      ]),
    ).animate().fadeIn(delay: 300.ms);
  }
}
