import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/helpers.dart';
import '../providers/verification_provider.dart';
import '../../data/models/verification_result.dart';
import '../widgets/trust_score_gauge.dart';

/// AI News Verification screen
class VerificationScreen extends ConsumerStatefulWidget {
  final String? initialText;
  const VerificationScreen({super.key, this.initialText});

  @override
  ConsumerState<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends ConsumerState<VerificationScreen> {
  final _textController = TextEditingController();
  final List<String> _loadingMessages = [
    'Analyzing text and extracting claims...',
    'Cross-referencing with trusted news sources...',
    'Evaluating political bias and sentiment...',
    'Detecting manipulation techniques...',
    'Generating comprehensive report...',
  ];
  int _loadingIndex = 0;
  bool _isLoading = false;
  bool _hasAutoTriggered = false;

  @override
  void initState() {
    super.initState();
    // Auto-fill and trigger verification if initialText was provided
    if (widget.initialText != null && widget.initialText!.isNotEmpty) {
      _textController.text = widget.initialText!;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_hasAutoTriggered) {
          _hasAutoTriggered = true;
          _verify();
        }
      });
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _verify([String? overrideText]) async {
    final text = overrideText ?? _textController.text.trim();
    if (text.isEmpty) return;
    if (overrideText != null) {
      _textController.text = overrideText;
    }
    FocusScope.of(context).unfocus();
    
    setState(() {
      _isLoading = true;
      _loadingIndex = 0;
    });

    _cycleLoadingMessages();

    await ref.read(verificationNotifierProvider.notifier).verify(text);

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _cycleLoadingMessages() async {
    while (_isLoading && mounted) {
      await Future.delayed(const Duration(milliseconds: 1500));
      if (_isLoading && mounted) {
        setState(() {
          _loadingIndex = (_loadingIndex + 1) % _loadingMessages.length;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final resultAsync = ref.watch(verificationNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12, left: 20, right: 20, bottom: 20),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('AI Fact-Checker', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('Paste any headline or article to verify', style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 14)),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 8),
                // Input area
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.lightCard,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: _textController,
                        maxLines: 5,
                        minLines: 3,
                        decoration: InputDecoration(
                          hintText: 'Paste a news URL, headline, article, or claim here...',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          fillColor: Colors.transparent,
                          filled: true,
                          hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).textTheme.bodySmall?.color),
                        ),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: resultAsync.isLoading ? null : _verify,
                          icon: resultAsync.isLoading
                              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Icon(Icons.verified_user_rounded, color: Colors.white),
                          label: Text(resultAsync.isLoading ? 'Analyzing...' : 'Verify with AI', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 200.ms, duration: 400.ms),

                const SizedBox(height: 16),
                // Quick Examples
                Text('Quick Examples', style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildExampleChip('Elections postponed to next year due to security concerns'),
                    _buildExampleChip('New tax policy cuts corporate rates by 15%'),
                    _buildExampleChip('https://example-news-site.com/article-123'),
                  ],
                ).animate().fadeIn(delay: 300.ms),

                const SizedBox(height: 24),

                // Results
                resultAsync.when(
                  data: (result) {
                    if (result == null) return _buildPlaceholder(context);
                    return _buildResults(context, result);
                  },
                  loading: () => _buildLoadingState(context),
                  error: (e, _) => Center(child: Text('Error: $e', style: const TextStyle(color: AppColors.fake))),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 40),
        Icon(Icons.fact_check_outlined, size: 80, color: AppColors.primary.withValues(alpha: 0.2)),
        const SizedBox(height: 16),
        Text('Enter text above to get started', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        Text('Our AI will analyze credibility, bias, and sources', style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
      ],
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildLoadingState(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 32),
        SizedBox(width: 60, height: 60, child: CircularProgressIndicator(strokeWidth: 4, color: AppColors.primary))
            .animate(onPlay: (c) => c.repeat()).rotate(duration: 1500.ms),
        const SizedBox(height: 20),
        const Text('Analyzing with AI...', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: Text(
            _loadingMessages[_loadingIndex],
            key: ValueKey(_loadingIndex),
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildExampleChip(String text) {
    return ActionChip(
      label: Text(
        text.length > 30 ? '${text.substring(0, 27)}...' : text,
        style: const TextStyle(fontSize: 12),
      ),
      backgroundColor: AppColors.primary.withValues(alpha: 0.05),
      side: BorderSide(color: AppColors.primary.withValues(alpha: 0.2)),
      onPressed: () => _verify(text),
    );
  }

  Widget _buildResults(BuildContext context, VerificationResult result) {
    return Column(
      children: [
        // Trust Score
        Center(child: TrustScoreGauge(score: result.trustScore)),
        const SizedBox(height: 8),
        Center(child: Text(Helpers.getTrustLabel(result.trustScore), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.getTrustScoreColor(result.trustScore)))),
        const SizedBox(height: 24),
        // Fact-check result
        AnalysisCard(
          icon: result.isLikelyFake ? Icons.dangerous_rounded : Icons.check_circle_rounded,
          title: 'Fact-Check: ${result.factCheckLabel}',
          content: result.aiExplanation,
          color: result.isLikelyFake ? AppColors.fake : AppColors.verified,
          index: 0,
        ),
        // Key Facts
        if (result.keyFacts.isNotEmpty)
          AnalysisCard(icon: Icons.list_alt_rounded, title: 'Key Facts Extracted', content: result.keyFacts.map((f) => '• $f').join('\\n'), color: AppColors.primary, index: 1),
        // Claims
        if (result.verifiedClaims.isNotEmpty)
          AnalysisCard(icon: Icons.verified_rounded, title: 'Verified Claims', content: result.verifiedClaims.map((c) => '• $c').join('\\n'), color: AppColors.verified, index: 2),
        if (result.unverifiedClaims.isNotEmpty)
          AnalysisCard(icon: Icons.help_outline_rounded, title: 'Unverified/False Claims', content: result.unverifiedClaims.map((c) => '• $c').join('\\n'), color: AppColors.fake, index: 3),
        // Bias & Sentiment Analysis
        AnalysisCard(icon: Icons.balance_rounded, title: 'Bias & Sentiment Analysis', content: '${result.biasAnalysis}\\n\\nSentiment: ${result.sentimentScore > 0 ? 'Positive' : result.sentimentScore < 0 ? 'Negative' : 'Neutral'} (${result.sentimentScore.toStringAsFixed(2)})', color: AppColors.info, index: 4),
        // Manipulation Techniques
        if (result.manipulationTechniques.isNotEmpty)
          AnalysisCard(icon: Icons.warning_amber_rounded, title: 'Propaganda / Manipulation', content: result.manipulationTechniques.map((t) => '• $t').join('\\n'), color: AppColors.warning, index: 5),
        // Source Reliability
        AnalysisCard(icon: Icons.source_rounded, title: 'Source Reliability', content: result.sourceReliability, color: AppColors.warning, index: 6),
        // Trusted sources
        if (result.trustedSources.isNotEmpty)
          AnalysisCard(
            icon: Icons.link_rounded,
            title: 'Reference Sources',
            content: result.trustedSources.map((s) => '• $s').join('\\n'),
            color: AppColors.accent,
            index: 7,
          ),
        const SizedBox(height: 16),
        // Actions
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  _textController.clear();
                  ref.read(verificationNotifierProvider.notifier).clear();
                },
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('New Verification'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  // ignore: deprecated_member_use
                  Share.share('I verified this news using CivicLens AI:\\n\\n"${result.inputText}"\\n\\nTrust Score: ${result.trustScore.toInt()}%\\nFact-Check: ${result.factCheckLabel}\\n\\nDownload CivicLens to verify news!');
                },
                icon: const Icon(Icons.share_rounded, color: Colors.white),
                label: const Text('Share Result', style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 80),
      ],
    );
  }
}
