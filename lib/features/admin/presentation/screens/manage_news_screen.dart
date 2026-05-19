import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../home/data/models/news_model.dart';
import '../../../home/presentation/providers/home_provider.dart';

/// Admin screen for managing news articles
class ManageNewsScreen extends ConsumerStatefulWidget {
  const ManageNewsScreen({super.key});

  @override
  ConsumerState<ManageNewsScreen> createState() => _ManageNewsScreenState();
}

class _ManageNewsScreenState extends ConsumerState<ManageNewsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _contentCtrl = TextEditingController();
  final _sourceCtrl = TextEditingController();
  final _imageUrlCtrl = TextEditingController();
  String _selectedCategory = AppConstants.newsCategories[1];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _contentCtrl.dispose();
    _sourceCtrl.dispose();
    _imageUrlCtrl.dispose();
    super.dispose();
  }

  void _showAddNewsDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 20, right: 20, top: 20),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[400], borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 20),
                Text('Add News Article', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 20),
                TextFormField(controller: _titleCtrl, decoration: const InputDecoration(labelText: 'Title'), validator: (v) => v == null || v.isEmpty ? 'Required' : null),
                const SizedBox(height: 14),
                TextFormField(controller: _descCtrl, decoration: const InputDecoration(labelText: 'Description'), maxLines: 2),
                const SizedBox(height: 14),
                TextFormField(controller: _contentCtrl, decoration: const InputDecoration(labelText: 'Full Content'), maxLines: 4),
                const SizedBox(height: 14),
                TextFormField(controller: _sourceCtrl, decoration: const InputDecoration(labelText: 'Source')),
                const SizedBox(height: 14),
                TextFormField(controller: _imageUrlCtrl, decoration: const InputDecoration(labelText: 'Image URL (optional)')),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  items: AppConstants.newsCategories.where((c) => c != 'All').map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setState(() => _selectedCategory = v!),
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity, height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) return;
                      final news = NewsModel(
                        id: '', title: _titleCtrl.text.trim(), description: _descCtrl.text.trim(),
                        content: _contentCtrl.text.trim(), source: _sourceCtrl.text.trim(),
                        imageUrl: _imageUrlCtrl.text.trim().isNotEmpty ? _imageUrlCtrl.text.trim() : null,
                        category: _selectedCategory, publishedAt: DateTime.now(), createdAt: DateTime.now(),
                      );
                      await ref.read(newsRepositoryProvider).addNews(news);
                      if (ctx.mounted) Navigator.pop(ctx);
                      ref.invalidate(latestNewsProvider);
                      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('News article added!')));
                    },
                    icon: const Icon(Icons.publish_rounded, color: Colors.white),
                    label: const Text('Publish', style: TextStyle(color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final newsAsync = ref.watch(latestNewsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Manage News')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddNewsDialog,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add News'),
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
      ),
      body: newsAsync.when(
        data: (news) => ListView.builder(
          padding: const EdgeInsets.only(bottom: 80),
          itemCount: news.length,
          itemBuilder: (_, i) {
            final n = news[i];
            return ListTile(
              leading: Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: n.isFake ? AppColors.fake.withValues(alpha: 0.1) : AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(n.isFake ? Icons.dangerous_rounded : Icons.article_rounded, color: n.isFake ? AppColors.fake : AppColors.primary),
              ),
              title: Text(n.title, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text('${n.source} • ${n.category}', style: Theme.of(context).textTheme.bodySmall),
              trailing: PopupMenuButton(itemBuilder: (_) => [
                const PopupMenuItem(value: 'verify', child: Text('Mark Verified')),
                const PopupMenuItem(value: 'fake', child: Text('Flag as Fake', style: TextStyle(color: AppColors.fake))),
                const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: AppColors.fake))),
              ], onSelected: (val) async {
                if (val == 'verify') await ref.read(newsRepositoryProvider).updateNews(n.id, {'isVerified': true, 'isFake': false});
                if (val == 'fake') await ref.read(newsRepositoryProvider).updateNews(n.id, {'isFake': true, 'isVerified': false});
                if (val == 'delete') await ref.read(newsRepositoryProvider).deleteNews(n.id);
                ref.invalidate(latestNewsProvider);
              }),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
