import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../politicians/data/models/politician_model.dart';
import '../../../politicians/presentation/providers/politician_provider.dart';

/// Admin screen for managing politicians
class ManagePoliticiansScreen extends ConsumerStatefulWidget {
  const ManagePoliticiansScreen({super.key});

  @override
  ConsumerState<ManagePoliticiansScreen> createState() => _ManagePoliticiansScreenState();
}

class _ManagePoliticiansScreenState extends ConsumerState<ManagePoliticiansScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _constituencyCtrl = TextEditingController();
  final _educationCtrl = TextEditingController();
  String _selectedParty = AppConstants.politicalParties.first;
  String _selectedState = AppConstants.indianStates.first;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _constituencyCtrl.dispose();
    _educationCtrl.dispose();
    super.dispose();
  }

  void _showAddDialog() {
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
                Text('Add Politician', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 20),
                TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_rounded)),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _selectedParty,
                  items: AppConstants.politicalParties.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                  onChanged: (v) => setState(() => _selectedParty = v!),
                  decoration: const InputDecoration(labelText: 'Party', prefixIcon: Icon(Icons.groups_rounded)),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _selectedState,
                  items: AppConstants.indianStates.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) => setState(() => _selectedState = v!),
                  decoration: const InputDecoration(labelText: 'State', prefixIcon: Icon(Icons.location_on_rounded)),
                ),
                const SizedBox(height: 14),
                TextFormField(controller: _constituencyCtrl, decoration: const InputDecoration(labelText: 'Constituency', prefixIcon: Icon(Icons.map_rounded)),
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null),
                const SizedBox(height: 14),
                TextFormField(controller: _educationCtrl, decoration: const InputDecoration(labelText: 'Education', prefixIcon: Icon(Icons.school_rounded))),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity, height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) return;
                      final politician = PoliticianModel(
                        id: '', name: _nameCtrl.text.trim(), party: _selectedParty, state: _selectedState,
                        constituency: _constituencyCtrl.text.trim(), education: _educationCtrl.text.trim(),
                        createdAt: DateTime.now(), updatedAt: DateTime.now(),
                      );
                      await ref.read(politicianRepositoryProvider).addPolitician(politician);
                      if (ctx.mounted) Navigator.pop(ctx);
                      ref.invalidate(politiciansListProvider);
                      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Politician added successfully!')));
                    },
                    icon: const Icon(Icons.add_rounded, color: Colors.white),
                    label: const Text('Add Politician', style: TextStyle(color: Colors.white)),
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
    final politiciansAsync = ref.watch(politiciansListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Manage Politicians')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: politiciansAsync.when(
        data: (politicians) => ListView.builder(
          padding: const EdgeInsets.only(bottom: 80),
          itemCount: politicians.length,
          itemBuilder: (_, i) {
            final p = politicians[i];
            return ListTile(
              leading: CircleAvatar(backgroundColor: AppColors.getPartyColor(p.party).withValues(alpha: 0.2),
                child: Text(p.name.isNotEmpty ? p.name[0] : '?', style: TextStyle(color: AppColors.getPartyColor(p.party), fontWeight: FontWeight.w700))),
              title: Text(p.name),
              subtitle: Text('${p.party} • ${p.state}'),
              trailing: PopupMenuButton(itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: AppColors.fake))),
              ], onSelected: (val) async {
                if (val == 'delete') {
                  await ref.read(politicianRepositoryProvider).deletePolitician(p.id);
                  ref.invalidate(politiciansListProvider);
                }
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
