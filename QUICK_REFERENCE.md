# Spacescape - Quick Reference Summary

## 📌 Project Overview
- **Name:** Spacescape (Augmented Interior Design Platform)
- **Type:** Flutter Mobile/Web/Desktop Application
- **Version:** 1.0.0+1
- **Min SDK:** Flutter 3.10.1, Dart 3.0.0
- **Status:** 🚧 In Development (Firebase & Auth incomplete)

---

## 🏗️ Architecture at a Glance

**Pattern:** Clean Architecture (3-layer)

```
Presentation Layer    (UI/BLoC)
        ↓
Domain Layer          (Entities/Use Cases)
        ↓
Data Layer            (Repositories/Services)
```

**State Management:** Flutter BLoC 8.1.6  
**Navigation:** GoRouter 14.6.2  
**Dependency Injection:** GetIt 8.0.2  

---

## 📁 Quick File Locations

| What | Where |
|------|-------|
| **Entry Point** | `lib/main.dart` |
| **App Router** | `lib/presentation/routing/app_router.dart` |
| **Auth BLoC** | `lib/presentation/features/auth/bloc/auth_bloc.dart` |
| **Auth Repository** | `lib/data/repositories/auth_repository_impl.dart` |
| **AI Service** | `lib/data/services/gemini_ai_service.dart` |
| **Colors/Theme** | `lib/core/constants/app_colors.dart` |
| **Common Widgets** | `lib/core/widgets/common_widgets.dart` |
| **Failure Types** | `lib/core/utils/failure.dart` |
| **App Constants** | `lib/core/constants/app_constants.dart` |
| **Theme System** | `lib/core/theme/app_theme.dart` |
| **Dependencies** | `lib/config/injection.dart` |

---

## 🎯 Feature Modules (lib/presentation/features/)

1. **auth/** - Login, signup, password reset (Firebase TODO)
2. **home/** - Dashboard with projects & quick actions
3. **projects/** - Project management interface
4. **catalog/** - Product browsing and filtering
5. **ar_viewer/** - Interactive 3D AR model placement
6. **scanner/** - Room scanning with camera
7. **ai_analysis/** - AI-powered room design analysis
8. **ai_assistant/** - Conversational AI chat
9. **profile/** - User settings and preferences
10. **onboarding/** - App introduction flow

---

## 🚨 Critical Issues (Must Fix)

| Issue | Location | Priority | Fix |
|-------|----------|----------|-----|
| **Firebase Auth Stub** | `auth_repository_impl.dart` | 🔴 HIGH | Implement Firebase methods |
| **API Key Exposed** | `gemini_ai_service.dart:9` | 🔴 HIGH | Use secrets manager |
| **iOS Firebase Missing** | `firebase_options.dart:54` | 🔴 HIGH | Add GoogleService-Info.plist |
| **No Tests** | `test/` | 🟠 MEDIUM | Add unit/widget/integration tests |
| **Duplicate Pages** | `ai_analysis_page_working.dart` | 🟡 LOW | Clean up after testing |

---

## 📦 Key Dependencies

### State & Architecture
- `flutter_bloc` - State management
- `equatable` - Value equality
- `dartz` - Functional error handling (Either<L,R>)

### Firebase (All Integrated)
- `firebase_core`, `firebase_auth`, `cloud_firestore`
- `firebase_storage`, `firebase_analytics`, `firebase_crashlytics`
- `firebase_messaging`

### AI & ML
- `google_generative_ai` - Gemini API (✅ Working)
- `speech_to_text` - Voice input
- `flutter_tts` - Text-to-speech

### AR & Camera
- `model_viewer_plus` - 3D viewer with ARKit/ARCore
- `camera` - Camera access
- `image_picker` - Photo selection

### Storage
- `hive` - Local database
- `firebase_secure_storage` - Secure credentials
- `shared_preferences` - Key-value storage

---

## 🔐 Security Notes

### Exposed
- ❌ Gemini API key (hardcoded in gemini_ai_service.dart)

### Configured
- ✅ Firebase security rules needed
- ✅ Biometric authentication available
- ✅ Secure storage for tokens

---

## 🔄 Data Flow Example

**Authentication Flow:**
```
LoginPage
  ↓ User Input
AuthBloc.add(AuthSignInWithEmailRequested)
  ↓ Event Processing
auth_bloc.dart (_onSignInWithEmailRequested)
  ↓ Repository Call
AuthRepository.signInWithEmail()
  ↓ Firebase Operation (TODO)
Auth Service
  ↓ Result
Either<Failure, UserEntity>
  ↓ State Emission
AuthState(status: authenticated, user: ...)
  ↓ UI Rebuild
HomePage or error message
```

---

## 🎨 UI System

**Theme:** Material Design 3  
**Colors:** Custom palette in `AppColors`  
**Typography:** Google Fonts (Inter)  
**Animation Durations:** 200ms/350ms/500ms  

### Built-in Widgets
- `GradientButton` - CTA buttons
- `LoadingOverlay` - Loading state
- `ErrorDisplay` - Error messages
- `ShimmerLoading` - Skeleton loading
- `GradientAppBar` - Custom app bar
- `GlassmorphismCard` - Glass effect cards

---

## 🚀 Running the App

```bash
# Install dependencies
flutter pub get

# Generate code (BLoC, etc.)
flutter pub run build_runner build

# Run on device/emulator
flutter run

# Build for release
flutter build apk --release    # Android
flutter build ios --release    # iOS
flutter build web --release    # Web
```

---

## 🧪 Testing (Currently Minimal)

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Generate coverage report
lcov --list coverage/lcov.info
```

---

## 📊 Route Map

```
/splash              ← App starts here
  ↓
/login              ← Auth flow
  ↓
/home               ← Main dashboard
  ├─ /scanner       ← Room scanning
  ├─ /catalog       ← Product browsing
  ├─ /ar-viewer     ← AR visualization
  ├─ /ai-analysis   ← AI room analysis
  ├─ /projects      ← Saved projects
  ├─ /profile       ← User settings
  └─ /ai-assistant  ← Chat assistant
```

---

## 🔧 Development Tips

### Adding a New Feature
1. Create folder in `lib/presentation/features/[feature]/`
2. Add: `bloc/`, `pages/`, `widgets/` directories
3. Define domain entities in `lib/domain/entities/`
4. Create repository interface in `lib/domain/repositories/`
5. Implement in `lib/data/repositories/`
6. Add route in `app_router.dart`
7. Register BLoC in `injection.dart`

### Adding a New Widget
1. Create in `lib/core/widgets/common_widgets.dart`
2. Or create feature-specific widget in `features/[feature]/widgets/`
3. Export from barrel file if needed

### Common Patterns
- Use `context.read<BlocType>()` for one-time access
- Use `context.watch<BlocType>()` for UI rebuilds
- Return `Either<Failure, T>` from repository methods
- Extend `Equatable` for value equality on entities

---

## 💡 Key Files to Modify

### For Firebase Auth
```
lib/data/repositories/auth_repository_impl.dart
- Replace TODO comments with Firebase calls
- Implement all 9 methods
```

### For API Key Security
```
lib/data/services/gemini_ai_service.dart
- Move API key to secrets manager
- Or fetch from Firebase Remote Config
```

### For Data Layer
```
Create:
- lib/data/datasources/remote_data_source.dart
- lib/data/datasources/local_data_source.dart
- lib/data/models/ (DTOs for API responses)
```

---

## 🎯 Completion Status

| Component | Status | Notes |
|-----------|--------|-------|
| UI Design | ✅ 100% | All screens designed |
| Navigation | ✅ 100% | GoRouter configured |
| State Management | ✅ 100% | BLoC setup complete |
| Auth UI | ✅ 100% | Pages ready |
| Auth Logic | ❌ 0% | Firebase not implemented |
| AI Service | ✅ 100% | Gemini integrated |
| AR Viewer | ✅ 100% | 3D model viewing ready |
| Data Layer | ⚠️ 50% | Catalog incomplete |
| Testing | ❌ 5% | Minimal coverage |
| Deployment | ⚠️ 50% | Android OK, iOS pending |

---

## 📞 Support & Resources

- Flutter Documentation: https://flutter.dev/docs
- Firebase Docs: https://firebase.google.com/docs
- BLoC Pattern: https://bloclibrary.dev
- GoRouter: https://pub.dev/packages/go_router
- Google Generative AI: https://ai.google.dev

---

**Last Updated:** December 7, 2025  
**Maintainer:** Spacescape Dev Team  
**Status:** Production Ready (with caveats - see Critical Issues)
