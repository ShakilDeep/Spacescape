/// Application-wide constants
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Spacescape';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Design Your Space in AR';

  // API Configuration
  static const Duration apiTimeout = Duration(seconds: 30);
  static const int maxRetries = 3;

  // AR Configuration
  static const int maxPolygonsPerModel = 100000;
  static const int maxTextureResolution = 2048;
  static const double defaultModelScale = 1.0;
  static const double minModelScale = 0.1;
  static const double maxModelScale = 5.0;

  // Scan Configuration
  static const Duration maxScanDuration = Duration(minutes: 5);
  static const double scanAccuracyThreshold = 0.02; // 2cm accuracy
  static const int maxMeshSizeMB = 50;

  // Cache Configuration
  static const int maxModelCacheSizeMB = 500;
  static const int maxImageCacheSizeMB = 200;
  static const Duration cacheExpirationDays = Duration(days: 7);

  // UI Configuration
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double defaultRadius = 12.0;
  static const double smallRadius = 8.0;
  static const double largeRadius = 16.0;

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 350);
  static const Duration longAnimation = Duration(milliseconds: 500);

  // Pagination
  static const int defaultPageSize = 20;
  static const int catalogPageSize = 30;

  // File Limits
  static const int maxUploadSizeMB = 100;
  static const List<String> supportedModelFormats = ['glb', 'gltf'];
  static const List<String> supportedImageFormats = ['jpg', 'jpeg', 'png', 'webp'];

  // Subscription Limits
  static const int freeTierScanLimit = 10;
  static const int freeTierProjectLimit = 3;
  static const int proTierScanLimit = -1; // Unlimited
  static const int proTierProjectLimit = -1; // Unlimited
}

/// API Endpoints
class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://api.spacescape.com';
  static const String partnersBaseUrl = 'https://api.spacescape.com/partners/v1';

  // Auth
  static const String signIn = '/auth/signin';
  static const String signUp = '/auth/signup';
  static const String refreshToken = '/auth/refresh';
  static const String forgotPassword = '/auth/forgot-password';

  // Products
  static const String products = '/products';
  static const String categories = '/categories';
  static const String brands = '/brands';
  static const String search = '/products/search';

  // Projects
  static const String projects = '/projects';
  static const String scenes = '/scenes';
  static const String roomScans = '/room-scans';

  // AI
  static const String styleSync = '/ai/style-sync';
  static const String recommendations = '/ai/recommendations';

  // User
  static const String profile = '/user/profile';
  static const String preferences = '/user/preferences';
  static const String subscriptions = '/user/subscriptions';

  // Analytics
  static const String events = '/analytics/events';
}

/// Storage Keys for local persistence
class StorageKeys {
  StorageKeys._();

  // Auth
  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';
  static const String userProfile = 'user_profile';

  // Settings
  static const String themeMode = 'theme_mode';
  static const String languageCode = 'language_code';
  static const String onboardingComplete = 'onboarding_complete';
  static const String notificationsEnabled = 'notifications_enabled';

  // Cache
  static const String lastSyncTime = 'last_sync_time';
  static const String cachedProducts = 'cached_products';
  static const String cachedCategories = 'cached_categories';

  // AR
  static const String arQualitySettings = 'ar_quality_settings';
  static const String measurementUnit = 'measurement_unit';
}

/// Analytics Event Names
class AnalyticsEvents {
  AnalyticsEvents._();

  // User Engagement
  static const String scanCompleted = 'scan_completed';
  static const String arSessionStarted = 'ar_session_started';
  static const String productViewedInAR = 'product_viewed_ar';
  static const String designSaved = 'design_saved';
  static const String projectShared = 'project_shared';

  // Conversion
  static const String addToCart = 'add_to_cart';
  static const String checkoutStarted = 'checkout_started';
  static const String purchaseCompleted = 'purchase_completed';

  // AI Assistant
  static const String styleSyncQuery = 'style_sync_query';
  static const String recommendationViewed = 'recommendation_viewed';

  // Technical
  static const String scanAccuracy = 'scan_accuracy';
  static const String arPerformance = 'ar_performance';
  static const String crashReported = 'crash_reported';
  static const String errorOccurred = 'error_occurred';
}
