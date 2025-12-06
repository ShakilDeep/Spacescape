import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/extensions/extensions.dart';

class ProjectDetailPage extends StatelessWidget {
  final String projectId;
  const ProjectDetailPage({super.key, required this.projectId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Living Room Project'),
        actions: [
          IconButton(icon: const Icon(Icons.share), onPressed: () {}),
          IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 200,
              decoration: BoxDecoration(color: AppColors.grey200, borderRadius: BorderRadius.circular(12)),
              child: const Center(child: Icon(Icons.living, size: 80, color: AppColors.grey400)),
            ),
            const SizedBox(height: 24),
            Text('Room Details', style: context.textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStat(context, '4.5m × 3.2m', 'Dimensions'),
                _buildStat(context, '14.4 m²', 'Area'),
                _buildStat(context, '5', 'Items'),
              ],
            ),
            const Divider(height: 32),
            Text('Placed Items', style: context.textTheme.titleMedium),
            const SizedBox(height: 12),
            ...List.generate(3, (i) => _buildItemTile(context, i)),
            const SizedBox(height: 24),
            Text('Total: \$1,450', style: context.textTheme.headlineSmall?.copyWith(color: AppColors.primary)),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(child: OutlinedButton.icon(onPressed: () => context.push('/ar-viewer', extra: {'projectId': projectId}), icon: const Icon(Icons.view_in_ar), label: const Text('View in AR'))),
              const SizedBox(width: 12),
              Expanded(child: ElevatedButton.icon(onPressed: () {}, icon: const Icon(Icons.shopping_cart), label: const Text('Buy All'))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat(BuildContext context, String value, String label) {
    return Column(children: [
      Text(value, style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
      Text(label, style: context.textTheme.bodySmall?.copyWith(color: AppColors.grey500)),
    ]);
  }

  Widget _buildItemTile(BuildContext context, int index) {
    return ListTile(
      leading: Container(width: 50, height: 50, decoration: BoxDecoration(color: AppColors.grey200, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.chair, color: AppColors.grey400)),
      title: Text('Furniture Item ${index + 1}'),
      subtitle: Text('\$${(index + 1) * 299}'),
      trailing: IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.error), onPressed: () {}),
    );
  }
}
