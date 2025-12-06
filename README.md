# Spacescape - Augmented Interior Design App

<p align="center">
  <b>Revolutionize home design with AR-powered visualization</b>
</p>

---

## 📱 Overview

Spacescape is a Flutter-based mobile application that combines AI-powered 3D room scanning, photorealistic AR furniture visualization, and smart design recommendations to help users visualize and design their living spaces.

### Key Features

- **🏠 Intelligent Room Scanner** - Scan any room using your phone's camera
- **🪑 AR Visualization** - Place true-to-scale furniture in your space
- **🤖 StyleSync AI Assistant** - Get personalized design recommendations
- **🛒 E-commerce Integration** - Browse and purchase from partner brands
- **📁 Project Management** - Save, organize, and share your designs

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.10.0+
- Dart 3.0.0+
- Android Studio / Xcode
- Firebase account

### Installation

```bash
# Clone the repository
git clone https://github.com/yourusername/spacescape.git
cd spacescape

# Install dependencies
flutter pub get

# Run the app
flutter run
```

### Firebase Setup

1. Create a Firebase project at https://console.firebase.google.com
2. Add Android and iOS apps
3. Download configuration files:
   - `google-services.json` → `android/app/`
   - `GoogleService-Info.plist` → `ios/Runner/`
4. Enable Authentication, Firestore, and Storage

## 📂 Project Structure

```
lib/
├── main.dart                 # App entry point
├── config/                   # Configuration
├── core/                     # Core functionality
│   ├── constants/            # Constants, colors
│   ├── extensions/           # Dart extensions
│   ├── theme/                # App theming
│   ├── utils/                # Utilities
│   └── widgets/              # Shared widgets
├── data/                     # Data layer
│   ├── datasources/          # Data sources
│   ├── models/               # Data models
│   └── repositories/         # Repository implementations
├── domain/                   # Domain layer
│   ├── entities/             # Business entities
│   ├── repositories/         # Repository interfaces
│   └── usecases/             # Use cases
└── presentation/             # Presentation layer
    ├── features/             # Feature modules
    └── routing/              # Navigation
```

## 🏗️ Architecture

- **Clean Architecture** with separation of concerns
- **flutter_bloc** for state management
- **go_router** for navigation
- **get_it** for dependency injection

## 🧪 Testing

```bash
flutter test
flutter test --coverage
```

## 🚢 Deployment

```bash
# Android
flutter build apk --release
flutter build appbundle --release

# iOS
flutter build ios --release
```

## 📄 License

MIT License - see [LICENSE](LICENSE) for details.

---

<p align="center">Made with ❤️ by the Spacescape Team</p>
