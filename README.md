# Spacescape - Augmented Interior Design Platform

<p align="center">
  <b>Revolutionize home design with AR-powered visualization</b>
</p>

---

## 📱 Overview

Spacescape is a cutting-edge Flutter-based mobile application that transforms how people design and visualize their living spaces. By combining AI-powered 3D room scanning, photorealistic AR furniture visualization, and intelligent design recommendations, Spacescape empowers users to create beautiful, functional interiors with confidence.

### Key Features

- **🏠 Intelligent Room Scanner** - Digitize any room using your phone's camera
- **🪑 AR Visualization** - Place true-to-scale furniture in your space with augmented reality
- **🤖 AI Design Assistant** - Get personalized recommendations powered by Google Gemini
- **🛒 E-commerce Integration** - Browse and purchase furniture from partner brands
- **📁 Project Management** - Save, organize, and share your design projects
- **🎤 Voice Commands** - Interact with the AI assistant using speech
- **📱 Biometric Security** - Secure authentication with fingerprint or face recognition

---

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.10.0+
- Dart 3.0.0+
- Android Studio / Xcode
- Firebase account
- Google Gemini AI API key

### Installation

```bash
# Clone the repository
git clone https://github.com/yourusername/spacescape.git
cd spacescape

# Install dependencies
flutter pub get

# Set up environment variables (see below)

# Run the app
flutter run
```

### Environment Variables

Create a `.env` file in the root of the project with your API keys:

```
GEMINI_API_KEY=your_gemini_api_key_here
```

For mobile platforms, configure API keys through platform-specific methods:

**Android:** Add to `android/local.properties`:
```
gemini.api.key=your_gemini_api_key_here
```

**iOS:** Add to `ios/Runner/Info.plist`:
```xml
<key>GEMINI_API_KEY</key>
<string>your_gemini_api_key_here</string>
```

**Web:** Set as environment variable when building:
```bash
flutter build web --dart-define=GEMINI_API_KEY=your_gemini_api_key_here
```

### Firebase Setup

1. Create a Firebase project at https://console.firebase.google.com
2. Add Android and iOS apps
3. Download configuration files:
   - `google-services.json` → `android/app/`
   - `GoogleService-Info.plist` → `ios/Runner/`
4. Enable Authentication, Firestore, and Storage

---

## 🏗️ Architecture

Spacescape follows Clean Architecture principles with a well-structured multi-layer architecture:

### Layers Structure
```
lib/
├── main.dart                 # App entry point
├── config/                   # Configuration & DI
│   ├── firebase_options.dart # Firebase platform configs
│   └── injection.dart       # Dependency injection setup
├── core/                     # Shared functionality
│   ├── constants/            # Constants, colors
│   ├── extensions/           # Dart extensions
│   ├── theme/                # App theming
│   ├── utils/                # Utilities & error handling
│   └── widgets/              # Shared UI components
├── domain/                   # Business logic layer
│   ├── entities/             # Domain models
│   ├── repositories/         # Abstract interfaces
│   └── usecases/             # Use case implementations
├── data/                     # Data access layer
│   ├── datasources/          # Remote/Local data sources
│   ├── models/               # Data transfer objects
│   ├── repositories/         # Repository implementations
│   ├── mappers/              # DTO to Entity mappers
│   └── services/             # External services
└── presentation/             # UI layer
    ├── features/             # Feature modules
    │   ├── auth/             # Authentication
    │   ├── home/             # Home dashboard
    │   ├── projects/         # Project management
    │   ├── catalog/          # Product catalog
    │   ├── ar_viewer/        # AR visualization
    │   ├── scanner/          # Room scanning
    │   ├── ai_analysis/      # AI-powered analysis
    │   ├── ai_assistant/     # AI chat assistant
    │   ├── profile/          # User profile
    │   └── onboarding/       # Onboarding flow
    ├── widgets/              # Reusable UI components
    └── routing/              # Navigation configuration
```

### Core Technologies

- **State Management**: Flutter BLoC for predictable state management
- **Navigation**: Go Router for declarative routing with deep linking
- **Dependency Injection**: GetIt for service location
- **Functional Programming**: Dartz for error handling with Either type
- **Firebase**: Complete backend solution (Auth, Firestore, Storage)
- **AR Framework**: model_viewer_plus for cross-platform AR support
- **AI Integration**: Google Generative AI for design recommendations

---

## 🎯 Feature Modules

### 1. Authentication System

**Supported Methods**:
- Email/Password authentication
- Google Sign-In
- Apple Sign-In
- Biometric authentication (Touch ID/Face ID)

**Security Features**:
- Firebase Authentication backend
- Secure password reset flow
- Session management
- Biometric fallback authentication

### 2. Room Scanner

Digitize physical spaces using your device's camera:

**Capabilities**:
- Real-time room dimension capture
- Wall detection and boundary mapping
- Opening identification (doors, windows)
- Corner detection and room shape analysis
- Progress tracking with visual feedback

**Technical Implementation**:
- Camera access with `camera` package
- Computer vision algorithms for feature detection
- Point cloud generation and 3D mesh reconstruction
- Spatial mapping and alignment

### 3. AR Visualization

Place and manipulate virtual furniture in real spaces:

**Interaction Modes**:
- **Translation**: Move items along X/Y axes
- **Rotation**: Rotate items in 3D space
- **Scaling**: Adjust item dimensions

**Features**:
- True-to-scale rendering
- Multi-platform AR support (ARKit/ARCore)
- Item customization (colors, materials)
- Pricing information for placed items
- Snapshot capture and sharing

### 4. AI Analysis & Assistant

Intelligent design recommendations powered by Google Gemini:

**AI Analysis**:
- Room image analysis for design insights
- Style identification and scoring
- Lighting analysis with suggestions
- Color palette recommendations
- Furniture layout optimization
- Budget estimation for improvements

**AI Assistant**:
- Natural language conversation about design
- Voice input support with speech-to-text
- Text-to-speech responses
- Contextual design advice

### 5. Product Catalog

Browse and select furniture for your designs:

**Features**:
- Category-based browsing
- Advanced search and filtering
- Detailed product information
- 3D model previews
- Pricing and availability

### 6. Project Management

Organize and manage your design projects:

**Capabilities**:
- Save room scans and AR arrangements
- Project naming and categorization
- Timeline tracking
- Collaboration features
- Export and sharing options

---

## 🔧 Development

### Project Structure

The application follows a feature-first organization:

```
presentation/features/
├── auth/          # Authentication flows
├── home/          # Dashboard and navigation
├── scanner/       # Room scanning functionality
├── ar_viewer/     # AR visualization
├── catalog/       # Product browsing
├── projects/      # Project management
├── ai_analysis/   # AI-powered room analysis
├── ai_assistant/  # Conversational AI
├── profile/       # User settings
└── onboarding/    # First-time user experience
```

### State Management

We use Flutter BLoC with the event-driven pattern:

- Events trigger state changes
- States represent UI conditions
- BLoCs process events and emit states
- Repository pattern for data access

### Dependency Injection

GetIt is used for service location:

```dart
// Registration
getIt.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl());

// Usage
final authRepository = getIt<AuthRepository>();
```

### Error Handling

Functional error handling with Dartz Either type:

```dart
Future<Either<Failure, User>> signIn(String email, String password);
```

---

## 🧪 Testing

### Unit Tests

Test business logic and use cases:

```bash
flutter test
```

### Widget Tests

Test UI components in isolation:

```bash
flutter test -- plain-name "widget"
```

### Integration Tests

Test complete user flows:

```bash
flutter test integration_test/
```

### Coverage

Generate test coverage reports:

```bash
flutter test --coverage
```

---

## 🚢 Deployment

### Android

```bash
# Debug APK
flutter build apk

# Release APK
flutter build apk --release

# App Bundle (for Play Store)
flutter build appbundle --release
```

### iOS

```bash
# Release build
flutter build ios --release

# Archive in Xcode for App Store submission
```

### Web

```bash
# Build for web deployment
flutter build web --release
```

---

## 🔐 Security

### Data Protection

- All network traffic encrypted with HTTPS
- Firebase Authentication for secure user management
- Encrypted local storage with flutter_secure_storage
- API keys secured through environment variables

### Privacy

- User data stored in compliance with GDPR
- Opt-in analytics and crash reporting
- Clear data retention and deletion policies
- Minimal data collection practices

---

## 📱 Supported Platforms

- **Android**: API 21+ (5.0 Lollipop)
- **iOS**: 12.0+
- **Web**: Modern browsers with WebGL support
- **Desktop**: Experimental support via Flutter desktop

---

## 🛠️ Dependencies

### Core Framework
- Flutter SDK 3.10+
- Dart 3.0+

### UI & Design
- cupertino_icons: iOS-style icons
- google_fonts: Dynamic font loading
- flutter_svg: SVG rendering
- lottie: Animated graphics
- shimmer: Loading skeleton effects

### State Management
- flutter_bloc: Event-driven state management
- equatable: Value equality for clean comparison

### Backend Services
- firebase_core: Firebase initialization
- firebase_auth: Authentication
- cloud_firestore: Real-time database
- firebase_storage: Cloud storage
- firebase_analytics: User analytics

### AR & 3D
- model_viewer_plus: 3D model viewer with AR support
- vector_math: 3D mathematical operations

### AI & Machine Learning
- google_generative_ai: Gemini API integration
- speech_to_text: Voice input
- flutter_tts: Text-to-speech output

### Utilities
- get_it: Dependency injection
- dio: HTTP client
- hive: Lightweight local database
- shared_preferences: Simple key-value storage
- image_picker: Media selection
- camera: Camera access
- url_launcher: External URL opening

---

## 🤝 Contributing

We welcome contributions to Spacescape! Here's how you can help:

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Open a pull request

### Code Standards

- Follow Flutter style guide
- Write meaningful commit messages
- Include tests for new features
- Document public APIs
- Keep PRs focused and small

---

## 🐛 Troubleshooting

### Common Issues

1. **Firebase configuration errors**
   - Ensure configuration files are in correct locations
   - Verify Firebase project settings match app identifiers

2. **AR functionality not working**
   - Check device compatibility
   - Verify AR framework installation
   - Ensure camera permissions are granted

3. **AI analysis failures**
   - Confirm Gemini API key is correctly configured
   - Check internet connectivity
   - Verify image format and size requirements

### Getting Help

- Check existing GitHub issues
- Review documentation
- Join our developer community
- Contact support team

---

## 📄 License

MIT License - see [LICENSE](LICENSE) for details.

---

## 🙏 Acknowledgments

- Google for Flutter and Firebase platforms
- The open-source community for countless packages
- Designers and developers who contributed to the project
- Users who provided valuable feedback

---

<p align="center">Made with ❤️ by the Spacescape Team</p>