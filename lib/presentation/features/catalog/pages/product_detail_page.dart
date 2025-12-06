import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/common_widgets.dart';

class ProductDetailPage extends StatelessWidget {
  final String productId;

  const ProductDetailPage({super.key, required this.productId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildAppBar(context),
          SliverToBoxAdapter(child: _buildProductInfo(context)),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 350,
      pinned: true,
      actions: [
        IconButton(icon: const Icon(Icons.favorite_border), onPressed: () {}),
        IconButton(icon: const Icon(Icons.share), onPressed: () {}),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          color: AppColors.grey100,
          child: const Icon(Icons.chair, size: 120, color: AppColors.grey400),
        ),
      ),
    );
  }

  Widget _buildProductInfo(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Modern Lounge Chair', style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('By Premium Furniture Co.', style: context.textTheme.bodyMedium?.copyWith(color: AppColors.grey500)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('\$599', style: context.textTheme.headlineSmall?.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold)),
                  Text('\$799', style: context.textTheme.bodySmall?.copyWith(color: AppColors.grey500, decoration: TextDecoration.lineThrough)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.star, color: AppColors.warning, size: 20),
              const SizedBox(width: 4),
              Text('4.8', style: context.textTheme.titleSmall),
              Text(' (128 reviews)', style: context.textTheme.bodySmall?.copyWith(color: AppColors.grey500)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                child: Text('In Stock', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.w500)),
              ),
            ],
          ),
          const Divider(height: 32),
          Text('Colors', style: context.textTheme.titleMedium),
          const SizedBox(height: 12),
          Row(
            children: [Colors.brown, Colors.grey, Colors.black, Colors.blue[900]!].map((color) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: AppColors.grey300, width: 2)),
              ),
            )).toList(),
          ),
          const SizedBox(height: 24),
          Text('Dimensions', style: context.textTheme.titleMedium),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildDimension(context, 'Width', '85 cm'),
              _buildDimension(context, 'Height', '90 cm'),
              _buildDimension(context, 'Depth', '75 cm'),
            ],
          ),
          const SizedBox(height: 24),
          Text('Description', style: context.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(
            'Experience unparalleled comfort with our Modern Lounge Chair. Crafted with premium materials and designed with ergonomic support in mind, this chair is perfect for any living room or office space.',
            style: context.textTheme.bodyMedium?.copyWith(color: AppColors.grey600, height: 1.5),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildDimension(BuildContext context, String label, String value) {
    return Column(
      children: [
        Text(value, style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        Text(label, style: context.textTheme.bodySmall?.copyWith(color: AppColors.grey500)),
      ],
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        boxShadow: [BoxShadow(color: AppColors.shadowLight, blurRadius: 10, offset: const Offset(0, -2))],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.push('/ar-viewer', extra: {'productId': productId}),
                icon: const Icon(Icons.view_in_ar),
                label: const Text('View in AR'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.shopping_cart),
                label: const Text('Add to Cart'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
