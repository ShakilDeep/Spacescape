# Spacescape Architecture Documentation

## Overview

Spacescape follows **Clean Architecture** principles, ensuring separation of concerns, testability, and maintainability.

## Layers

### 1. Presentation Layer (`lib/presentation/`)

Handles UI and user interactions.

**Components:**
- **Pages** - Full screen views
- **Widgets** - Reusable UI components
- **BLoCs** - Business Logic Components for state management

**State Management:**
We use `flutter_bloc` with the following pattern:
- Events trigger state changes
- States represent UI state
- BLoCs process events and emit states

### 2. Domain Layer (`lib/domain/`)

Contains business logic, independent of external frameworks.

**Components:**
- **Entities** - Business objects (User, Product, Project)
- **Repositories** - Abstract interfaces for data operations
- **Use Cases** - Single-purpose business operations

### 3. Data Layer (`lib/data/`)

Implements data operations and external service integrations.

**Components:**
- **Models** - Data transfer objects with serialization
- **Repositories** - Concrete implementations of domain repositories
- **Data Sources** - Remote (API) and Local (Hive) data sources

## Data Flow

```
UI → BLoC → Use Case → Repository → Data Source → External Service
                                    ↓
                              Domain Entity
```

## Key Patterns

### Dependency Injection
Using `get_it` for service location:
```dart
final getIt = GetIt.instance;
getIt.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl());
```

### Error Handling
Using `dartz` Either type for functional error handling:
```dart
Future<Either<Failure, User>> getUser();
```

### Navigation
Using `go_router` for declarative routing with auth guards.

## Feature Modules

Each feature is self-contained:
```
feature/
├── bloc/          # State management
├── pages/         # Full screens
└── widgets/       # Feature-specific widgets
```

## Testing Strategy

- **Unit Tests** - Domain logic, BLoCs
- **Widget Tests** - UI components
- **Integration Tests** - Full user flows
