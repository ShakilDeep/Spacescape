import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../data/services/gemini_ai_service.dart';

class AIAnalysisPageWorking extends StatefulWidget {
  const AIAnalysisPageWorking({Key? key}) : super(key: key);

  @override
  State<AIAnalysisPageWorking> createState() => _AIAnalysisPageWorkingState();
}

class _AIAnalysisPageWorkingState extends State<AIAnalysisPageWorking> {
  final ImagePicker _picker = ImagePicker();
  final GeminiAIService _aiService = GeminiAIService();
  
  File? _selectedImage;
  RoomAnalysisResult? _analysisResult;
  bool _isAnalyzing = false;
  String? _errorMessage;

  Future<bool> _requestPermission(Permission permission) async {
    try {
      final status = await permission.request();
      return status.isGranted;
    } catch (e) {
      print('Permission error: $e');
      return false;
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      setState(() => _errorMessage = null);
      
      // Request permission if camera
      if (source == ImageSource.camera) {
        final hasPermission = await _requestPermission(Permission.camera);
        if (!hasPermission) {
          setState(() => _errorMessage = 'Camera permission denied');
          if (mounted) {
            context.showSnackBar('Camera permission is required to take photos', isError: true);
          }
          return;
        }
      } else {
        // Request gallery permission
        final hasPermission = await _requestPermission(Permission.photos);
        if (!hasPermission) {
          setState(() => _errorMessage = 'Photo library permission denied');
          if (mounted) {
            context.showSnackBar('Photo library permission is required', isError: true);
          }
          return;
        }
      }

      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        if (mounted) {
          setState(() {
            _selectedImage = File(pickedFile.path);
            _errorMessage = null;
          });
          context.showSnackBar('Image selected successfully');
        }
      }
    } catch (e) {
      print('Pick image error: $e');
      if (mounted) {
        setState(() => _errorMessage = 'Failed to pick image: $e');
        context.showSnackBar('Error picking image: $e', isError: true);
      }
    }
  }

  Future<void> _analyzeImage() async {
    if (_selectedImage == null) {
      setState(() => _errorMessage = 'Please select an image first');
      return;
    }
    
    if (!mounted) return;
    
    setState(() {
      _isAnalyzing = true;
      _errorMessage = null;
    });

    try {
      // Show analyzing message
      if (mounted) {
        context.showSnackBar('Analyzing your room...', duration: const Duration(seconds: 5));
      }

      final result = await _aiService.analyzeRoomImage(_selectedImage!);
      
      if (mounted) {
        setState(() {
          _analysisResult = result;
          _isAnalyzing = false;
        });
        context.showSnackBar('Analysis complete!');
      }
    } on AIAnalysisException catch (e) {
      print('AI Analysis Exception: $e');
      if (mounted) {
        setState(() {
          _errorMessage = 'AI Analysis Error: ${e.message}';
          _isAnalyzing = false;
        });
        context.showSnackBar('Analysis failed: ${e.message}', isError: true);
      }
    } catch (e) {
      print('Analysis error: $e');
      if (mounted) {
        setState(() {
          _errorMessage = 'Analysis failed: ${e.toString()}';
          _isAnalyzing = false;
        });
        context.showSnackBar('Error during analysis: $e', isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'AI Room Analysis',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // Error Message
              if (_errorMessage != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade900.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade600),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: Colors.red.shade200),
                  ),
                ),
              const SizedBox(height: 16),

              // Upload Section - Only show when no image selected
              if (_selectedImage == null && _analysisResult == null) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.purple.withOpacity(0.1),
                        Colors.cyan.withOpacity(0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.purple.withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'Upload a photo of your room',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Get instant AI-powered design recommendations',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[300],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Camera Button
                      GestureDetector(
                        onTap: () => _pickImage(ImageSource.camera),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.purple.shade400,
                                Colors.purple.shade600,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.camera_alt, color: Colors.white),
                              const SizedBox(width: 12),
                              const Text(
                                'Take Photo',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      // Gallery Button
                      GestureDetector(
                        onTap: () => _pickImage(ImageSource.gallery),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.cyan.shade400,
                                Colors.blue.shade600,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.image, color: Colors.white),
                              const SizedBox(width: 12),
                              const Text(
                                'Choose from Gallery',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                // What We Analyze
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade900,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'What We Analyze',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...[
                        ('💡 Lighting', 'Quality and distribution of light'),
                        ('🎨 Colors', 'Color palette and harmony'),
                        ('🛋️ Furniture', 'Layout and arrangement'),
                        ('📐 Space', 'Utilization and flow'),
                      ].map((item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.$1, style: const TextStyle(fontSize: 18)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                item.$2,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[400],
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                    ],
                  ),
                ),
              ],

              // Image Preview Section
              if (_selectedImage != null && _analysisResult == null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    _selectedImage!,
                    height: 300,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedImage = null),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Center(
                            child: Text(
                              'Change Photo',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: _isAnalyzing ? null : _analyzeImage,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.purple.shade400,
                                Colors.cyan.shade400,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: _isAnalyzing
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'Analyze',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              // Results Section
              if (_analysisResult != null) ..._buildResultsSection(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildResultsSection() {
    return [
      const SizedBox(height: 20),
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.purple.shade600.withOpacity(0.3),
              Colors.cyan.shade600.withOpacity(0.3),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            const Text(
              'Room Analysis Results',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            _buildScoreCard(
              'Overall Score',
              _analysisResult!.overallScore.toString(),
              Colors.purple,
            ),
            const SizedBox(height: 12),
            _buildScoreCard(
              'Lighting Quality',
              _analysisResult!.lightingAnalysis.score.toString(),
              Colors.orange,
            ),
            const SizedBox(height: 12),
            _buildScoreCard(
              'Color Palette',
              _analysisResult!.colorPalette.score.toString(),
              Colors.pink,
            ),
            const SizedBox(height: 20),
            // Room Type
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade900,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Text(
                    'Room Type:',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _analysisResult!.roomType,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            // Current Style
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade900,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Text(
                    'Current Style:',
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _analysisResult!.currentStyle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_analysisResult!.styleRecommendations.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(color: Colors.grey),
              const SizedBox(height: 16),
              const Text(
                'Style Recommendations',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              ..._analysisResult!.styleRecommendations.map((rec) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  '• $rec',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[300],
                    height: 1.5,
                  ),
                ),
              )),
            ],
            if (_analysisResult!.quickWins.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(color: Colors.grey),
              const SizedBox(height: 16),
              const Text(
                'Quick Wins',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              ..._analysisResult!.quickWins.map((win) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text(
                  '• $win',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.green[300],
                    height: 1.5,
                  ),
                ),
              )),
            ],
          ],
        ),
      ),
      const SizedBox(height: 20),
      GestureDetector(
        onTap: () => setState(() {
          _selectedImage = null;
          _analysisResult = null;
          _errorMessage = null;
        }),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.cyan.shade400, Colors.blue.shade600],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Center(
            child: Text(
              'Analyze Another Room',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    ];
  }

  Widget _buildScoreCard(String label, String score, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade900,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [color, color.withOpacity(0.6)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$score/100',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
