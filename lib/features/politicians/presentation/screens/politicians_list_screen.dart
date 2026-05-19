import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/skeleton_loader.dart';
import '../../../../core/widgets/error_widget.dart';
import '../providers/politician_provider.dart';
import '../widgets/politician_card.dart';

/// Politicians list screen with search and filters
class PoliticiansListScreen extends ConsumerWidget {
  const PoliticiansListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final politiciansAsync = ref.watch(politiciansListProvider);
    final selectedState = ref.watch(selectedStateFilterProvider);
    final selectedParty = ref.watch(selectedPartyFilterProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 12, left: 20, right: 20, bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Politicians', style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('Explore elected representatives', style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
          ),
          // Search bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                onChanged: (q) => ref.read(politicianSearchQueryProvider.notifier).state = q,
                decoration: InputDecoration(
                  hintText: 'Search politicians...',
                  prefixIcon: const Icon(Icons.search_rounded, size: 22),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Theme.of(context).dividerColor)),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          // Filters
          SliverToBoxAdapter(
            child: SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildFilterChip(context, ref, 'State', selectedState, AppConstants.indianStates, (val) => ref.read(selectedStateFilterProvider.notifier).state = val),
                  const SizedBox(width: 8),
                  _buildFilterChip(context, ref, 'Party', selectedParty, AppConstants.politicalParties, (val) => ref.read(selectedPartyFilterProvider.notifier).state = val),
                  if (selectedState != null || selectedParty != null) ...[
                    const SizedBox(width: 8),
                    ActionChip(
                      label: const Text('Clear'),
                      avatar: const Icon(Icons.clear_rounded, size: 16),
                      onPressed: () {
                        ref.read(selectedStateFilterProvider.notifier).state = null;
                        ref.read(selectedPartyFilterProvider.notifier).state = null;
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          // List
          politiciansAsync.when(
            data: (politicians) {
              if (politicians.isEmpty) {
                return SliverFillRemaining(child: AppErrorWidget.empty(title: 'No politicians found', message: 'Try adjusting your filters'));
              }
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => PoliticianCard(politician: politicians[index], index: index),
                  childCount: politicians.length,
                ),
              );
            },
            loading: () => SliverList(delegate: SliverChildBuilderDelegate((_, _) => SkeletonLoader.politicianCard(), childCount: 8)),
            error: (e, _) => SliverFillRemaining(child: AppErrorWidget(message: e.toString(), onRetry: () => ref.invalidate(politiciansListProvider))),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildFilterChip(BuildContext context, WidgetRef ref, String label, String? selected, List<String> options, ValueChanged<String?> onSelected) {
    return PopupMenuButton<String>(
      onSelected: (val) => onSelected(val == selected ? null : val),
      itemBuilder: (_) => options.map((o) => PopupMenuItem(value: o, child: Text(o, style: TextStyle(fontWeight: o == selected ? FontWeight.w700 : FontWeight.w400)))).toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected != null ? AppColors.primary.withValues(alpha: 0.15) : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected != null ? AppColors.primary : Theme.of(context).dividerColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(selected ?? label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: selected != null ? AppColors.primary : null)),
            const SizedBox(width: 4),
            Icon(Icons.arrow_drop_down_rounded, size: 20, color: selected != null ? AppColors.primary : null),
          ],
        ),
      ),
    );
  }
}
