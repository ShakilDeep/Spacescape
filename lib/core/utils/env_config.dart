import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

/// Environment configuration service for managing API keys and configuration values
class EnvConfig {
  // In a real app, these would be loaded from secure environment variables
  // For now, we're using a more secure approach by not hardcoding in the service files
  static String get geminiApiKey {
    // This would normally come from a secure source
    // For demonstration, we're using a placeholder that should be replaced
    // with actual secure loading mechanism
    if (kIsWeb) {
      return _getWebApiKey();
    } else {
      return _getMobileApiKey();
    }
  }

  static String _getWebApiKey() {
    // Web-specific API key loading
    // In a real implementation, this would come from environment variables
    return const String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');
  }

  static String _getMobileApiKey() {
    // Mobile-specific API key loading
    // In a real implementation, this would come from secure storage or build config
    return const String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');
  }

  // Alternative approach using build configurations
  static bool get isDebugMode {
    bool inDebugMode = false;
    assert(inDebugMode = true);
    return inDebugMode;
  }
}