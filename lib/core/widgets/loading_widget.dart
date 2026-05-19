import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_colors.dart';

/// Premium loading widget with animated indicator
class LoadingWidget extends StatelessWidget {
  final String? message;
  final double size;
  final bool useScaffold;

  const LoadingWidget({
    super.key,
    this.message,
    this.size = 48,
    this.useScaffold = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildAnimatedLoader(context),
          if (message != null) ...[
            const SizedBox(height: 20),
            Text(
              message!,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .fadeIn(duration: 600.ms)
                .then()
                .fadeOut(duration: 600.ms),
          ],
        ],
      ),
    );

    if (useScaffold) {
      return Scaffold(body: content);
    }
    return content;
  }

  Widget _buildAnimatedLoader(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer ring
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColors.primary.withValues(alpha: 0.3),
              ),
            ),
          )
              .animate(onPlay: (c) => c.repeat())
              .rotate(duration: 2000.ms, curve: Curves.linear),
          // Inner ring
          SizedBox(
            width: size * 0.65,
            height: size * 0.65,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
            ),
          )
              .animate(onPlay: (c) => c.repeat())
              .rotate(duration: 1500.ms, curve: Curves.linear),
          // Center dot
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scale(begin: const Offset(0.8, 0.8), end: const Offset(1.2, 1.2), duration: 800.ms),
        ],
      ),
    );
  }
}
