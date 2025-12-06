# Spacescape - Technical Analysis & Implementation Details

## 🔬 Deep Technical Breakdown

### 1. State Management Architecture

#### AuthBloc Implementation
**Location:** `lib/presentation/features/auth/bloc/auth_bloc.dart`

**Events:** 11 different events
```dart
AuthCheckRequested              // Check current user on startup
AuthSignInWithEmailRequested    // Email/password login
AuthSignUpWithEmailRequested    // Registration
AuthSignInWithGoogleRequested   // Google OAuth
AuthSignInWithAppleRequested    // Apple Sign-In
AuthSignInWithBiometricsRequested // Fingerprint/Face ID
AuthSignOutRequested            // Logout
AuthPasswordResetRequested      // Forgot password
AuthProfileUpdateRequested      // Update user profile
AuthPreferencesUpdateRequested  // Update settings
AuthErrorCleared                // Clear error message
```

**States:** Single state class with immutable properties
```dart
enum AuthStatus {
  initial,        // App startup
  loading,        // Async operation in progress
  authenticated,  // User logged in
  unauthenticated,// User not logged in
  error           // Error occurred
}

class AuthState extends Equatable {
  final AuthStatus status;
  final UserEntity? user;
  final bool biometricsAvailable;
  final String? errorMessage;
  
  // Computed properties
  bool get isLoading => status == AuthStatus.loading;
  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get hasError => status == AuthStatus.error && errorMessage != null;
}
```

**Pattern:** Event-driven with streamlined emission
- Each event maps to one handler method
- Handler emits state with copyWith
- BLoC manages subscription lifecycle

---

### 2. Error Handling Strategy

#### Either<L, R> Pattern (dartz)
**Location:** `lib/core/utils/failure.dart`

**Usage Pattern:**
```dart
result.fold(
  (failure) {
    // Handle left side (error)
    emit(state.copyWith(
      status: AuthStatus.error,
      errorMessage: failure.message,
    ));
  },
  (user) {
    // Handle right side (success)
    emit(state.copyWith(
      status: AuthStatus.authenticated,
      user: user,
    ));
  },
);
```

**Failure Hierarchy:**
```
Failure (abstract)
├── ServerFailure (HTTP errors, API issues)
├── CacheFailure (Hive/local storage errors)
├── NetworkFailure (Connectivity issues)
├── AuthFailure (Auth state issues)
├── ValidationFailure (Input validation)
│   └── fieldErrors: Map<String, String>
├── PermissionFailure (Permission denied)
├── ARFailure (AR-specific errors)
└── UnknownFailure (Catch-all)
```

**Benefits:**
- Type-safe error handling
- Forces explicit error handling
- No null safety issues
- Composable error chains

---

### 3. Dependency Injection

#### GetIt Configuration
**Location:** `lib/config/injection.dart`

**Current Setup (Minimal):**
```dart
final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // Repositories (Singletons - created once)
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(),
  );

  // BLoCs (Factories - new instance each time)
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(authRepository: getIt<AuthRepository>()),
  );
}
```

**Expected Expansion:**
```dart
// Services
getIt.registerLazySingleton<GeminiAIService>(() => GeminiAIService());

// Repositories (all)
getIt.registerLazySingleton<CatalogRepository>(
  () => CatalogRepositoryImpl(getIt()),
);

// Data Sources
getIt.registerLazySingleton<RemoteDataSource>(() => RemoteDataSource());
getIt.registerLazySingleton<LocalDataSource>(() => LocalDataSource());

// BLoCs (all)
getIt.registerFactory<ProjectBloc>(() => ProjectBloc(getIt()));
getIt.registerFactory<CatalogBloc>(() => CatalogBloc(getIt()));
```

---

### 4. Navigation Implementation

#### GoRouter Setup
**Location:** `lib/presentation/routing/app_router.dart`

**Key Features:**
```dart
final GoRouter router = GoRouter(
  initialLocation: '/splash',
  debugLogDiagnostics: true,
  refreshListenable: GoRouterRefreshStream(authBloc.stream),
  redirect: (context, state) {
    // Auth-based routing logic
    final authState = authBloc.state;
    
    // Determine next route based on auth status
    if (authState.status == AuthStatus.initial) {
      return isSplash ? null : '/splash';
    }
    if (authState.status == AuthStatus.unauthenticated) {
      return isAuth || isOnboarding ? null : '/login';
    }
    if (authState.status == AuthStatus.authenticated) {
      return isAuth || isSplash ? '/home' : null;
    }
  },
  routes: [
    // Route definitions...
  ],
);
```

**Route Passing Data:**
```dart
GoRoute(
  path: '/ar-viewer',
  builder: (context, state) {
    final extra = state.extra as Map<String, dynamic>?;
    return ARViewerPage(
      projectId: extra?['projectId'],
      productId: extra?['productId'],
    );
  },
)
```

**Route Transitions:**
```dart
// Navigation from UI
context.go('/home');           // Replace
context.push('/ar-viewer');    // Navigate with history
context.pop();                 // Go back
```

---

### 5. Firebase Integration Points

#### Configured Plugins
```yaml
firebase_core: ^3.8.0         # Base
firebase_auth: ^5.3.3         # User auth (TODO)
cloud_firestore: ^5.5.0       # Database (TODO)
firebase_storage: ^12.3.6     # File storage (TODO)
firebase_analytics: ^11.3.6   # Event tracking (TODO)
firebase_crashlytics: ^4.1.6  # Crash reporting (TODO)
firebase_messaging: ^15.1.6   # Push notifications (TODO)
```

#### Initialization in main.dart
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase initialization
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Hive initialization (local caching)
  await Hive.initFlutter();

  // Dependency injection
  await configureDependencies();

  // System configuration
  await SystemChrome.setPreferredOrientations([...]);
  SystemChrome.setSystemUIOverlayStyle(...);

  runApp(const SpacescapeApp());
}
```

#### Missing iOS Configuration
**Issue:** `firebase_options.dart` line 54
```dart
// TODO: Add iOS configuration after creating iOS app in Firebase Console
```

**Required File:** `ios/Runner/GoogleService-Info.plist`
**Source:** Download from Firebase Console after creating iOS app

---

### 6. AI Service Integration

#### GeminiAIService Architecture
**Location:** `lib/data/services/gemini_ai_service.dart`

**Models Used:**
```dart
GenerativeModel _model            // For text generation
GenerativeModel _visionModel      // For image analysis
```

**Key Methods:**
```dart
// Analyze room from file
Future<RoomAnalysisResult> analyzeRoomImage(File imageFile)

// Analyze from bytes
Future<RoomAnalysisResult> analyzeRoomImageFromBytes(Uint8List imageBytes)

// Generate suggestions
Future<List<String>> getDesignSuggestions(String prompt)

// Chat interface
Future<String> chat(String message)
```

**Response Models:**
```dart
class RoomAnalysisResult {
  final double overallScore;
  final Map<String, AnalysisSection> sections;
  final ColorPaletteAnalysis colorAnalysis;
  final FurnitureLayoutAnalysis furnitureAnalysis;
  final List<FurnitureRecommendation> recommendations;
  final List<String> styleRecommendations;
  final List<String> quickWins;
  final Map<String, num> estimatedBudget;
  final String spaceUtilizationAnalysis;
}

class AnalysisSection {
  final String name;
  final String description;
  final String color;
  final List<String> keyPoints;
}

class ColorPaletteAnalysis {
  final List<String> colors;
  final List<String> suggestions;
  final String harmonyType;
}

class FurnitureLayoutAnalysis {
  final int score;
  final List<String> currentPieces;
  final List<String> suggestions;
}

class FurnitureRecommendation {
  final String name;
  final String reason;
  final String priority; // high/medium/low
}
```

**Security Issue:**
```dart
// ⚠️ EXPOSED - Line 9
static const String _apiKey = 'AIzaSyBJOQYWLOozDVAnJnDgL...';

// Should be:
// - Fetched from Firebase Remote Config
// - Or from secure environment variables
// - Or from Firebase Secrets Manager
```

---

### 7. AR Viewer Implementation

#### ARViewerPage Architecture
**Location:** `lib/presentation/features/ar_viewer/pages/ar_viewer_page.dart`

**AR Modes:**
```dart
enum ARMode { 
  translation,  // Move object
  rotation,     // Rotate object
  scale         // Resize object
}
```

**State Variables:**
```dart
_placedItems: List<PlacedItem>  // Currently placed models
_currentMode: ARMode            // Active interaction mode
_lightingIntensity: double      // Ambient lighting
_currentMaterial: String        // Selected material
_selectedItemIndex: int?        // Active item for editing
```

**PlacedItem Model:**
```dart
class PlacedItem {
  final String id;
  final String modelUrl;
  final Vector3 position;        // X, Y, Z coordinates
  final Vector3 rotation;        // Rotation in degrees
  final Vector3 scale;           // Scale factors
  final DateTime placedAt;
}
```

**Gesture Handling:**
- Two-finger drag: Translation
- Two-finger rotation: Rotate
- Pinch: Scale
- Long press: Delete item

---

### 8. Scanner Implementation

#### ScannerPage Architecture
**Location:** `lib/presentation/features/scanner/pages/scanner_page.dart`

**Constraints:**
```dart
maxScanDuration = Duration(minutes: 5)
scanAccuracyThreshold = 0.02  // 2cm accuracy
maxMeshSizeMB = 50
```

**Custom Painter:**
```dart
class ScanGridPainter extends CustomPainter {
  // Renders grid overlay
  // Shows scanning boundaries
  // Displays accuracy indicator
}
```

**Scan Process:**
1. Request camera permissions
2. Initialize camera with settings
3. Display real-time preview with grid
4. Track scan time and accuracy
5. Generate 3D mesh of room
6. Analyze dimensions and surfaces

**Output:** RoomScan entity with:
- Room dimensions (length, width, height)
- Surface analysis (walls, floor, ceiling)
- Opening detection (doors, windows)
- 3D mesh data

---

### 9. Entity Models Deep Dive

#### UserEntity
```dart
// Subscription tiers determine feature access
enum SubscriptionTier { free, pro, business }

class UserEntity {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String? phoneNumber;
  final SubscriptionTier subscriptionTier;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final bool emailVerified;
  final UserPreferences preferences;
  final UserStats stats;
  
  // Computed properties
  bool get isPro => subscriptionTier == SubscriptionTier.pro || 
                    subscriptionTier == SubscriptionTier.business;
  bool get isBusiness => subscriptionTier == SubscriptionTier.business;
  
  // Subscription limits
  int get scanLimit => isPro ? -1 : 10;  // -1 = unlimited
  int get projectLimit => isPro ? -1 : 3;
}

class UserPreferences {
  final bool notificationsEnabled;
  final String languageCode;
  final String themeMode;
  final String measurementUnit;
  final List<String> favoriteBrands;
  final List<String> favoriteCrStyles;
}

class UserStats {
  final int totalScans;
  final int totalProjects;
  final int productsViewed;
  final int productsAdded;
  final int totalSpent;
  final DateTime? lastActivityAt;
}
```

#### ProjectEntity
```dart
enum RoomType {
  livingRoom, bedroom, kitchen, bathroom, 
  homeOffice, diningRoom, hallway, basement
}

class ProjectEntity {
  final String id;
  final String userId;
  final String name;
  final RoomType roomType;
  final RoomScan roomScan;
  final List<SceneEntity> scenes;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class RoomScan {
  final RoomDimensions dimensions;
  final List<RoomSurface> surfaces;
  final List<RoomOpening> openings;
  final Uint8List? meshData;        // 3D mesh binary
  final double accuracy;             // Confidence score
}

class RoomDimensions {
  final double length;               // meters
  final double width;                // meters
  final double height;               // meters
  double get area => length * width; // computed
}

class RoomSurface {
  enum Type { wall, floor, ceiling }
  final Type type;
  final String color;
  final String material;
  final String condition;            // good/fair/poor
}

class RoomOpening {
  enum Type { door, window, arch }
  final Type type;
  final Vector3 position;
  final Vector3 dimensions;
}

class SceneEntity {
  final String id;
  final String name;
  final List<PlacedProduct> products;
  final DateTime createdAt;
  final bool isFavorited;
}

class PlacedProduct {
  final String productId;
  final String productName;
  final Vector3 position;
  final Vector3 rotation;
  final Vector3 scale;
  final String? materialSelected;
  final String? colorSelected;
}
```

#### ProductEntity
```dart
enum ProductCategory {
  furniture, decor, lighting, textiles,
  rugs, wallDecor, hardware, accessories
}

class ProductEntity {
  final String id;
  final String name;
  final String description;
  final double price;
  final double rating;
  final int reviews;
  final ProductCategory category;
  final String brand;
  final List<String> tags;
  
  // Media
  final List<String> images;
  final String? videoUrl;
  final String? modelUrl;            // GLB/GLTF for AR
  
  // Specifications
  final ProductDimensions dimensions;
  final List<ProductVariant> variants;
  final bool inStock;
  final int stockCount;
  
  // Commercial
  final String sku;
  final String partnerId;
  final String partnerUrl;           // Link to partner
  
  // Metadata
  final DateTime createdAt;
  final DateTime updatedAt;
}

class ProductDimensions {
  final double width;
  final double height;
  final double depth;
  final double weight;
  final String unit;                 // cm/m/in/ft
}

class ProductVariant {
  final String id;
  final String color;
  final String material;
  final String texture;
  final double priceModifier;
  final bool available;
}
```

---

### 10. Authentication Flow Diagram

```
┌─────────────┐
│  App Start  │
└──────┬──────┘
       │
       ▼
┌──────────────────┐
│ AuthCheckRequested
│ (Check current user)
└──────┬───────────┘
       │
       ├─ User Found
       │  └─ Emit: authenticated
       │     └─ Redirect to /home
       │
       └─ User Not Found
          └─ Emit: unauthenticated
             └─ Redirect to /login

┌──────────────────┐      ┌──────────────────┐
│   Login Page     │      │  Signup Page     │
└────────┬─────────┘      └────────┬─────────┘
         │                         │
         ├─ Email/Password         │
         ├─ Google OAuth           │
         ├─ Apple Sign-In          │
         └─ Biometrics            │
                                   │
                    ┌──────────────┘
                    │
                    ▼
         ┌──────────────────────┐
         │  AuthRepository      │
         │  (Firebase calls)    │
         └──────┬───────────────┘
                │
                ├─ Success
                │  └─ Return UserEntity
                │     └─ Emit: authenticated
                │        └─ Navigate to /home
                │
                └─ Failure
                   └─ Return Failure
                      └─ Emit: error
                         └─ Show error message
```

---

### 11. Widget State Management Pattern

#### Common Pattern in Features
```dart
class HomePage extends StatefulWidget {
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> 
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  
  @override
  void initState() {
    super.initState();
    _setupAnimations();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(...),
      body: BlocBuilder<YourBloc, YourState>(
        builder: (context, state) {
          if (state.isLoading) {
            return ShimmerLoading();
          }
          if (state.hasError) {
            return ErrorDisplay(message: state.error);
          }
          return _buildContent(state);
        },
      ),
    );
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }
}
```

---

### 12. Theme System Deep Dive

#### Color Palette
```dart
class AppColors {
  // Primary
  static const Color primary = Color(0xFF6C5CE7);
  static const Color primaryLight = Color(0xFFA29BFE);
  
  // Backgrounds
  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF8F9FA);
  
  // Text
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF666666);
  
  // Status
  static const Color success = Color(0xFF27AE60);
  static const Color warning = Color(0xFFF39C12);
  static const Color error = Color(0xFFE53935);
  
  // AR-specific
  static const Color arSuccess = Color(0xFF00FF00);
  static const Color arError = Color(0xFFFF4444);
}
```

#### Material Theme Creation
```dart
class AppTheme {
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.light(
      primary: AppColors.primary,
      surface: AppColors.surface,
      error: AppColors.error,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      contentPadding: EdgeInsets.all(12),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.error),
      ),
    ),
  );
}
```

---

### 13. Cache Strategy

#### Multi-Level Caching
```dart
// In-Memory Cache (fastest)
├── Image cache (cached_network_image)
├── BLoC state
└── AnimationController values

// Local Disk Cache (fast)
├── Hive database (models, products)
├── SharedPreferences (settings)
└── File system (downloaded models)

// Network Cache (slower)
└── Firebase Cloud Storage / API
```

#### Cache Expiration
```dart
class StorageKeys {
  static const Duration cacheExpirationDays = Duration(days: 7);
}
```

#### Hive Configuration
```dart
// In main.dart
await Hive.initFlutter();

// Hive registers adapters automatically
// Data stored in: /data/data/com.spacescape/cache/hive
```

---

### 14. Testing Structure (Current)

#### Minimal Test Setup
```dart
// test/widget_test.dart
void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    // Test code...
  });
}
```

#### Recommended Test Structure
```
test/
├── unit/
│   ├── domain/
│   │   ├── entities/
│   │   └── repositories/
│   └── data/
│       └── repositories/
├── widget/
│   ├── features/
│   │   ├── auth/
│   │   └── home/
│   └── core/
│       └── widgets/
├── bloc/
│   ├── auth_bloc_test.dart
│   └── others_test.dart
└── integration/
    ├── auth_flow_test.dart
    └── ar_flow_test.dart
```

---

### 15. Platform-Specific Configuration

#### Android (android/build.gradle.kts)
```kotlin
android {
  compileSdk = 34  // Android 14
  defaultConfig {
    minSdk = 21     // Android 5.0
    targetSdk = 34  // Android 14
  }
}
```

#### iOS (ios/Podfile)
```ruby
# Requires ARKit support
post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
  end
end
```

#### Web (web/index.html)
```html
<!-- Standard Flutter web setup -->
<!-- Requires modern browser with WebGL support -->
```

---

## 📊 Performance Metrics

### Expected Performance
- **App Start Time:** 2-3 seconds (cold)
- **Login:** 1-2 seconds
- **AR Model Load:** 1-3 seconds (model size dependent)
- **Image Analysis (AI):** 3-5 seconds (network dependent)
- **Memory Usage:** 150-250 MB (typical)
- **Build Size:** 40-60 MB (release build)

### Optimization Opportunities
1. Lazy load AR models on demand
2. Compress images before upload
3. Use WebP format for images
4. Implement model streaming
5. Add pagination for product lists

---

**Document Version:** 1.0  
**Last Updated:** December 7, 2025
