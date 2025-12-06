import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/extensions/extensions.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  bool _isScanning = false;
  double _progress = 0.0;
  String _scanStatus = 'Point your camera at the room';

  void _startScan() {
    setState(() {
      _isScanning = true;
      _progress = 0.0;
      _scanStatus = 'Scanning... Move slowly around the room';
    });
    
    // Simulate scanning progress
    Future.delayed(const Duration(milliseconds: 100), _updateProgress);
  }

  void _updateProgress() {
    if (!_isScanning) return;
    
    setState(() {
      _progress += 0.02;
      if (_progress >= 0.3 && _progress < 0.5) {
        _scanStatus = 'Detecting walls...';
      } else if (_progress >= 0.5 && _progress < 0.7) {
        _scanStatus = 'Mapping floor and ceiling...';
      } else if (_progress >= 0.7 && _progress < 0.9) {
        _scanStatus = 'Identifying openings...';
      } else if (_progress >= 0.9) {
        _scanStatus = 'Finalizing scan...';
      }
      
      if (_progress >= 1.0) {
        _isScanning = false;
        _showScanComplete();
        return;
      }
    });
    
    Future.delayed(const Duration(milliseconds: 100), _updateProgress);
  }

  void _showScanComplete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Scan Complete!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: AppColors.success, size: 64),
            const SizedBox(height: 16),
            Text(
              'Room scanned successfully',
              style: context.textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Dimensions: 4.5m × 3.2m × 2.8m',
              style: context.textTheme.bodyMedium?.copyWith(
                color: AppColors.grey500,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.push('/ar-viewer');
            },
            child: const Text('View in AR'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.pop();
            },
            child: const Text('Save Project'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera preview placeholder
          Container(
            width: double.infinity,
            height: double.infinity,
            color: AppColors.grey900,
            child: const Center(
              child: Icon(
                Icons.videocam,
                size: 64,
                color: AppColors.grey600,
              ),
            ),
          ),

          // AR overlay
          if (_isScanning) _buildScanOverlay(),

          // Top controls
          _buildTopBar(),

          // Bottom controls
          _buildBottomControls(),

          // Progress indicator
          if (_isScanning) _buildProgressIndicator(),
        ],
      ),
    );
  }

  Widget _buildScanOverlay() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: AppColors.arPrimary.withOpacity(0.5),
          width: 2,
        ),
      ),
      child: CustomPaint(
        painter: ScanGridPainter(),
        size: Size.infinite,
      ),
    );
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
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => context.pop(),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Icon(
                    _isScanning ? Icons.fiber_manual_record : Icons.circle_outlined,
                    color: _isScanning ? AppColors.error : Colors.white,
                    size: 12,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _scanStatus,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ],
              ),
            ),
            CircleAvatar(
              backgroundColor: Colors.black54,
              child: IconButton(
                icon: const Icon(Icons.help_outline, color: Colors.white),
                onPressed: () => _showHelpDialog(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(AppConstants.largePadding),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.black.withOpacity(0.8),
            ],
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Scan tips
              if (!_isScanning)
                Container(
                  margin: const EdgeInsets.only(bottom: 24),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.arSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lightbulb_outline, color: AppColors.warning),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Move slowly and keep all walls visible for best results',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Scan button
              GestureDetector(
                onTap: _isScanning ? null : _startScan,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                    color: _isScanning ? AppColors.error : Colors.transparent,
                  ),
                  child: Icon(
                    _isScanning ? Icons.stop : Icons.camera,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _isScanning ? 'Scanning...' : 'Tap to Start Scan',
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Positioned(
      bottom: 200,
      left: 24,
      right: 24,
      child: Column(
        children: [
          LinearProgressIndicator(
            value: _progress,
            backgroundColor: Colors.white24,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.arPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            '${(_progress * 100).toInt()}%',
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Scanning Tips'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTip(Icons.lightbulb, 'Ensure good lighting'),
            _buildTip(Icons.slow_motion_video, 'Move slowly and steadily'),
            _buildTip(Icons.crop_free, 'Capture all corners'),
            _buildTip(Icons.stay_current_portrait, 'Hold phone vertically'),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  Widget _buildTip(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

// Custom painter for scan grid overlay
class ScanGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.arPrimary.withOpacity(0.3)
      ..strokeWidth = 1;

    // Draw grid lines
    const spacing = 50.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Draw corner markers
    final cornerPaint = Paint()
      ..color = AppColors.arPrimary
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    const cornerSize = 30.0;
    
    // Top-left
    canvas.drawLine(const Offset(20, 20), const Offset(20 + cornerSize, 20), cornerPaint);
    canvas.drawLine(const Offset(20, 20), const Offset(20, 20 + cornerSize), cornerPaint);
    
    // Top-right
    canvas.drawLine(Offset(size.width - 20, 20), Offset(size.width - 20 - cornerSize, 20), cornerPaint);
    canvas.drawLine(Offset(size.width - 20, 20), Offset(size.width - 20, 20 + cornerSize), cornerPaint);
    
    // Bottom-left
    canvas.drawLine(Offset(20, size.height - 20), Offset(20 + cornerSize, size.height - 20), cornerPaint);
    canvas.drawLine(Offset(20, size.height - 20), Offset(20, size.height - 20 - cornerSize), cornerPaint);
    
    // Bottom-right
    canvas.drawLine(Offset(size.width - 20, size.height - 20), Offset(size.width - 20 - cornerSize, size.height - 20), cornerPaint);
    canvas.drawLine(Offset(size.width - 20, size.height - 20), Offset(size.width - 20, size.height - 20 - cornerSize), cornerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
