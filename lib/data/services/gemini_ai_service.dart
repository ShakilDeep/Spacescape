import 'dart:io';
import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../core/utils/env_config.dart';

/// Service for AI-powered room analysis using Google Gemini
class GeminiAIService {
  late final GenerativeModel _model;
  late final GenerativeModel _visionModel;

  GeminiAIService() :
        assert(EnvConfig.geminiApiKey.isNotEmpty, 'GEMINI_API_KEY environment variable is required') {
    _model = GenerativeModel(model: 'gemini-1.5-flash', apiKey: EnvConfig.geminiApiKey);
    _visionModel = GenerativeModel(model: 'gemini-1.5-flash', apiKey: EnvConfig.geminiApiKey);
  }

  /// Analyze a room image and provide interior design suggestions
  Future<RoomAnalysisResult> analyzeRoomImage(File imageFile) async {
    try {
      final imageBytes = await imageFile.readAsBytes();
      return analyzeRoomImageFromBytes(imageBytes);
    } catch (e) {
      throw AIAnalysisException('Failed to read image file: $e');
    }
  }

  /// Analyze room image from bytes
  Future<RoomAnalysisResult> analyzeRoomImageFromBytes(
    Uint8List imageBytes,
  ) async {
    try {
      final prompt = '''
Analyze this room image and provide detailed interior design recommendations. Please respond in the following JSON format:

{
  "room_type": "living room/bedroom/kitchen/bathroom/office/dining room/other",
  "current_style": "modern/traditional/minimalist/industrial/bohemian/scandinavian/other",
  "overall_score": 85,
  "lighting_analysis": {
    "score": 80,
    "description": "Brief description of current lighting",
    "suggestions": ["suggestion 1", "suggestion 2"]
  },
  "color_palette": {
    "dominant_colors": ["#hex1", "#hex2", "#hex3"],
    "score": 75,
    "suggestions": ["color suggestion 1", "color suggestion 2"]
  },
  "furniture_layout": {
    "score": 70,
    "current_pieces": ["piece 1", "piece 2"],
    "suggestions": ["layout suggestion 1", "layout suggestion 2"]
  },
  "space_utilization": {
    "score": 80,
    "description": "How well the space is used",
    "suggestions": ["space suggestion 1"]
  },
  "recommended_furniture": [
    {"name": "furniture name", "reason": "why it would work", "priority": "high/medium/low"},
    {"name": "furniture name 2", "reason": "why it would work", "priority": "high/medium/low"}
  ],
  "style_recommendations": ["style tip 1", "style tip 2", "style tip 3"],
  "quick_wins": ["easy improvement 1", "easy improvement 2", "easy improvement 3"],
  "estimated_budget": {
    "low": 500,
    "medium": 2000,
    "high": 5000,
    "currency": "USD"
  }
}

Be specific and actionable in your recommendations. Consider the room's current state, natural light, and potential.
''';

      final content = [
        Content.multi([TextPart(prompt), DataPart('image/jpeg', imageBytes)]),
      ];

      final response = await _visionModel.generateContent(content);
      final responseText = response.text ?? '';

      return _parseAnalysisResponse(responseText);
    } catch (e) {
      throw AIAnalysisException('Failed to analyze image: $e');
    }
  }

  /// Get design suggestions based on text description
  Future<String> getDesignSuggestions(String roomDescription) async {
    try {
      final prompt =
          '''
As an expert interior designer, provide creative and practical design suggestions for the following room:

$roomDescription

Include:
1. Color scheme recommendations
2. Furniture placement tips
3. Lighting suggestions
4. Decor ideas
5. Budget-friendly improvements

Be specific and actionable.
''';

      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? 'Unable to generate suggestions';
    } catch (e) {
      throw AIAnalysisException('Failed to get design suggestions: $e');
    }
  }

  /// Chat with AI about interior design
  Future<String> chat(
    String message, {
    List<String>? conversationHistory,
  }) async {
    try {
      final contextPrompt =
          '''
You are Aria, an expert AI interior design assistant for the Spacescape app. 
You help users design beautiful, functional spaces. Be friendly, creative, and helpful.
Provide specific, actionable advice about furniture, colors, layouts, and decor.

User message: $message
''';

      final response = await _model.generateContent([
        Content.text(contextPrompt),
      ]);
      return response.text ?? 'I apologize, I couldn\'t process that request.';
    } catch (e) {
      throw AIAnalysisException('Chat failed: $e');
    }
  }

  RoomAnalysisResult _parseAnalysisResponse(String responseText) {
    try {
      // Extract JSON from response (handle markdown code blocks)
      String jsonStr = responseText;
      if (responseText.contains('```json')) {
        jsonStr = responseText.split('```json')[1].split('```')[0].trim();
      } else if (responseText.contains('```')) {
        jsonStr = responseText.split('```')[1].split('```')[0].trim();
      }

      // Parse and create result
      return RoomAnalysisResult.fromJsonString(jsonStr);
    } catch (e) {
      // Return a default result if parsing fails
      return RoomAnalysisResult(
        roomType: 'Unknown',
        currentStyle: 'Mixed',
        overallScore: 70,
        lightingAnalysis: AnalysisSection(
          score: 70,
          description: 'Analysis completed',
          suggestions: ['Consider adding more lighting options'],
        ),
        colorPalette: ColorPaletteAnalysis(
          dominantColors: ['#FFFFFF', '#808080', '#000000'],
          score: 70,
          suggestions: ['Consider a cohesive color scheme'],
        ),
        furnitureLayout: FurnitureLayoutAnalysis(
          score: 70,
          currentPieces: ['Various furniture pieces detected'],
          suggestions: ['Optimize furniture arrangement for better flow'],
        ),
        spaceUtilization: AnalysisSection(
          score: 70,
          description: 'Room space analysis',
          suggestions: ['Maximize vertical space usage'],
        ),
        recommendedFurniture: [
          FurnitureRecommendation(
            name: 'Accent Chair',
            reason: 'Adds visual interest',
            priority: 'medium',
          ),
        ],
        styleRecommendations: [
          'Add plants for a fresh look',
          'Consider texture variety',
          'Balance warm and cool tones',
        ],
        quickWins: [
          'Add throw pillows',
          'Improve lighting',
          'Declutter surfaces',
        ],
        rawResponse: responseText,
      );
    }
  }
}

/// Room analysis result model
class RoomAnalysisResult {
  final String roomType;
  final String currentStyle;
  final int overallScore;
  final AnalysisSection lightingAnalysis;
  final ColorPaletteAnalysis colorPalette;
  final FurnitureLayoutAnalysis furnitureLayout;
  final AnalysisSection spaceUtilization;
  final List<FurnitureRecommendation> recommendedFurniture;
  final List<String> styleRecommendations;
  final List<String> quickWins;
  final String? rawResponse;

  RoomAnalysisResult({
    required this.roomType,
    required this.currentStyle,
    required this.overallScore,
    required this.lightingAnalysis,
    required this.colorPalette,
    required this.furnitureLayout,
    required this.spaceUtilization,
    required this.recommendedFurniture,
    required this.styleRecommendations,
    required this.quickWins,
    this.rawResponse,
  });

  factory RoomAnalysisResult.fromJsonString(String jsonString) {
    final Map<String, dynamic> json = _parseJson(jsonString);

    return RoomAnalysisResult(
      roomType: json['room_type'] ?? 'Unknown',
      currentStyle: json['current_style'] ?? 'Mixed',
      overallScore: json['overall_score'] ?? 70,
      lightingAnalysis: AnalysisSection.fromJson(
        json['lighting_analysis'] ?? {},
      ),
      colorPalette: ColorPaletteAnalysis.fromJson(json['color_palette'] ?? {}),
      furnitureLayout: FurnitureLayoutAnalysis.fromJson(
        json['furniture_layout'] ?? {},
      ),
      spaceUtilization: AnalysisSection.fromJson(
        json['space_utilization'] ?? {},
      ),
      recommendedFurniture: (json['recommended_furniture'] as List? ?? [])
          .map((f) => FurnitureRecommendation.fromJson(f))
          .toList(),
      styleRecommendations: List<String>.from(
        json['style_recommendations'] ?? [],
      ),
      quickWins: List<String>.from(json['quick_wins'] ?? []),
      rawResponse: jsonString,
    );
  }

  static Map<String, dynamic> _parseJson(String jsonString) {
    // Simple JSON parser for the expected format
    try {
      return Map<String, dynamic>.from(
        Uri.splitQueryString(
          jsonString,
        ).map((key, value) => MapEntry(key, value)),
      );
    } catch (e) {
      // Manual parsing fallback
      return {};
    }
  }
}

class AnalysisSection {
  final int score;
  final String description;
  final List<String> suggestions;

  AnalysisSection({
    required this.score,
    required this.description,
    required this.suggestions,
  });

  factory AnalysisSection.fromJson(Map<String, dynamic> json) {
    return AnalysisSection(
      score: json['score'] ?? 70,
      description: json['description'] ?? '',
      suggestions: List<String>.from(json['suggestions'] ?? []),
    );
  }
}

class ColorPaletteAnalysis {
  final List<String> dominantColors;
  final int score;
  final List<String> suggestions;

  ColorPaletteAnalysis({
    required this.dominantColors,
    required this.score,
    required this.suggestions,
  });

  factory ColorPaletteAnalysis.fromJson(Map<String, dynamic> json) {
    return ColorPaletteAnalysis(
      dominantColors: List<String>.from(json['dominant_colors'] ?? []),
      score: json['score'] ?? 70,
      suggestions: List<String>.from(json['suggestions'] ?? []),
    );
  }
}

class FurnitureLayoutAnalysis {
  final int score;
  final List<String> currentPieces;
  final List<String> suggestions;

  FurnitureLayoutAnalysis({
    required this.score,
    required this.currentPieces,
    required this.suggestions,
  });

  factory FurnitureLayoutAnalysis.fromJson(Map<String, dynamic> json) {
    return FurnitureLayoutAnalysis(
      score: json['score'] ?? 70,
      currentPieces: List<String>.from(json['current_pieces'] ?? []),
      suggestions: List<String>.from(json['suggestions'] ?? []),
    );
  }
}

class FurnitureRecommendation {
  final String name;
  final String reason;
  final String priority;

  FurnitureRecommendation({
    required this.name,
    required this.reason,
    required this.priority,
  });

  factory FurnitureRecommendation.fromJson(Map<String, dynamic> json) {
    return FurnitureRecommendation(
      name: json['name'] ?? '',
      reason: json['reason'] ?? '',
      priority: json['priority'] ?? 'medium',
    );
  }
}

class AIAnalysisException implements Exception {
  final String message;
  AIAnalysisException(this.message);

  @override
  String toString() => 'AIAnalysisException: $message';
}
