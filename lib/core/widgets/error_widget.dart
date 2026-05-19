import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/app_colors.dart';

/// Premium error widget with retry support
class AppErrorWidget extends StatelessWidget {
  final String title;
  final String? message;
  final VoidCallback? onRetry;
  final IconData icon;
  final bool useScaffold;

  const AppErrorWidget({
    super.key,
    this.title = 'Something went wrong',
    this.message,
    this.onRetry,
    this.icon = Icons.error_outline_rounded,
    this.useScaffold = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Error icon with animation
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.fake.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 48, color: AppColors.fake),
            )
                .animate()
                .scale(
                  begin: const Offset(0.5, 0.5),
                  end: const Offset(1.0, 1.0),
                  duration: 400.ms,
                  curve: Curves.elasticOut,
                )
                .fadeIn(duration: 300.ms),

            const SizedBox(height: 24),

            // Title
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 200.ms, duration: 300.ms),

            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ).animate().fadeIn(delay: 300.ms, duration: 300.ms),
            ],

            if (onRetry != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Try Again'),
              ).animate().fadeIn(delay: 400.ms, duration: 300.ms),
            ],
          ],
        ),
      ),
    ),
  );

  if (useScaffold) {
    return Scaffold(body: content);
  }
  return content;
  }

  /// Empty state widget
  factory AppErrorWidget.empty({
    String title = 'Nothing here yet',
    String? message,
    VoidCallback? onRetry,
  }) {
    return AppErrorWidget(
      title: title,
      message: message,
      onRetry: onRetry,
      icon: Icons.inbox_rounded,
    );
  }

  /// No connection widget
  factory AppErrorWidget.noConnection({VoidCallback? onRetry}) {
    return AppErrorWidget(
      title: 'No Internet Connection',
      message: 'Please check your connection and try again.',
      onRetry: onRetry,
      icon: Icons.wifi_off_rounded,
    );
  }
}
