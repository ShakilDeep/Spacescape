import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';

enum ARMode { translation, rotation, scale }

class ARViewerPage extends StatefulWidget {
  final String? projectId;
  final String? productId;

  const ARViewerPage({super.key, this.projectId, this.productId});

  @override
  State<ARViewerPage> createState() => _ARViewerPageState();
}

class _ARViewerPageState extends State<ARViewerPage> {
  ARMode _currentMode = ARMode.translation;
  bool _showToolbar = true;
  final List<PlacedItem> _placedItems = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // AR View placeholder
          Container(
            width: double.infinity,
            height: double.infinity,
            color: AppColors.grey900,
            child: const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.view_in_ar, size: 80, color: AppColors.grey600),
                  SizedBox(height: 16),
                  Text(
                    'AR View',
                    style: TextStyle(color: AppColors.grey500, fontSize: 18),
                  ),
                ],
              ),
            ),
          ),

          // Placed items indicators
          ..._buildPlacedItemIndicators(),

          // Top bar
          _buildTopBar(),

          // Mode toolbar
          if (_showToolbar) _buildModeToolbar(),

          // Bottom action bar
          _buildBottomBar(),
        ],
      ),
    );
  }

  List<Widget> _buildPlacedItemIndicators() {
    return _placedItems.map((item) {
      return Positioned(
        left: item.screenX - 20,
        top: item.screenY - 20,
        child: GestureDetector(
          onTap: () => _selectItem(item),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: item.isSelected ? AppColors.primary : AppColors.arSurface,
              shape: BoxShape.circle,
              border: Border.all(
                color: item.isSelected ? AppColors.arPrimary : Colors.white,
                width: 2,
              ),
            ),
            child: Icon(
              Icons.chair,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      );
    }).toList();
  }

  Widget _buildTopBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CircleAvatar(
              backgroundColor: Colors.black54,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => context.pop(),
              ),
            ),
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: IconButton(
                    icon: const Icon(Icons.undo, color: Colors.white),
                    onPressed: _placedItems.isNotEmpty ? _undoLastAction : null,
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: IconButton(
                    icon: Icon(
                      _showToolbar ? Icons.build : Icons.build_outlined,
                      color: Colors.white,
                    ),
                    onPressed: () => setState(() => _showToolbar = !_showToolbar),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: Colors.black54,
                  child: IconButton(
                    icon: const Icon(Icons.camera_alt, color: Colors.white),
                    onPressed: _takeSnapshot,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeToolbar() {
    return Positioned(
      right: 16,
      top: MediaQuery.of(context).size.height / 2 - 100,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black54,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildToolButton(
              icon: Icons.open_with,
              label: 'Move',
              mode: ARMode.translation,
            ),
            const SizedBox(height: 8),
            _buildToolButton(
              icon: Icons.rotate_right,
              label: 'Rotate',
              mode: ARMode.rotation,
            ),
            const SizedBox(height: 8),
            _buildToolButton(
              icon: Icons.zoom_out_map,
              label: 'Scale',
              mode: ARMode.scale,
            ),
            const Divider(color: Colors.white24, height: 24),
            IconButton(
              icon: const Icon(Icons.palette, color: Colors.white),
              onPressed: _showColorPicker,
              tooltip: 'Colors',
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: _deleteSelected,
              tooltip: 'Delete',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolButton({
    required IconData icon,
    required String label,
    required ARMode mode,
  }) {
    final isSelected = _currentMode == mode;
    return Tooltip(
      message: label,
      child: InkWell(
        onTap: () => setState(() => _currentMode = mode),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Price summary
              if (_placedItems.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.arSurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_placedItems.length} items',
                        style: const TextStyle(color: Colors.white),
                      ),
                      Text(
                        'Total: \$${_calculateTotal().toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: AppColors.arPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/catalog'),
                      icon: const Icon(Icons.add, color: Colors.white),
                      label: const Text('Add Furniture', style: TextStyle(color: Colors.white)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white54),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _saveProject,
                      icon: const Icon(Icons.save),
                      label: const Text('Save'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _selectItem(PlacedItem item) {
    setState(() {
      for (var i in _placedItems) {
        i.isSelected = i == item;
      }
    });
  }

  void _undoLastAction() {
    if (_placedItems.isNotEmpty) {
      setState(() {
        _placedItems.removeLast();
      });
    }
  }

  void _takeSnapshot() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Snapshot saved to gallery')),
    );
  }

  void _showColorPicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Color', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                Colors.brown,
                Colors.grey,
                Colors.black,
                Colors.white,
                Colors.blue,
                Colors.green,
              ].map((color) => GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.grey300),
                  ),
                ),
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteSelected() {
    setState(() {
      _placedItems.removeWhere((item) => item.isSelected);
    });
  }

  double _calculateTotal() {
    return _placedItems.fold(0.0, (sum, item) => sum + item.price);
  }

  void _saveProject() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save Project'),
        content: TextField(
          decoration: const InputDecoration(
            labelText: 'Project Name',
            hintText: 'Enter a name for your project',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Project saved successfully!')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class PlacedItem {
  final String id;
  final String name;
  final double price;
  double screenX;
  double screenY;
  bool isSelected;

  PlacedItem({
    required this.id,
    required this.name,
    required this.price,
    required this.screenX,
    required this.screenY,
    this.isSelected = false,
  });
}
