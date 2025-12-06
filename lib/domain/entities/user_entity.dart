import 'package:equatable/equatable.dart';

/// Subscription tier enum
enum SubscriptionTier {
  free,
  pro,
  business,
}

/// User entity representing authenticated user
class UserEntity extends Equatable {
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

  const UserEntity({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.phoneNumber,
    this.subscriptionTier = SubscriptionTier.free,
    required this.createdAt,
    this.lastLoginAt,
    this.emailVerified = false,
    this.preferences = const UserPreferences(),
    this.stats = const UserStats(),
  });

  bool get isPro => subscriptionTier == SubscriptionTier.pro || subscriptionTier == SubscriptionTier.business;
  bool get isBusiness => subscriptionTier == SubscriptionTier.business;

  UserEntity copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    String? phoneNumber,
    SubscriptionTier? subscriptionTier,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    bool? emailVerified,
    UserPreferences? preferences,
    UserStats? stats,
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      subscriptionTier: subscriptionTier ?? this.subscriptionTier,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      emailVerified: emailVerified ?? this.emailVerified,
      preferences: preferences ?? this.preferences,
      stats: stats ?? this.stats,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        displayName,
        photoUrl,
        phoneNumber,
        subscriptionTier,
        createdAt,
        lastLoginAt,
        emailVerified,
        preferences,
        stats,
      ];
}

/// User preferences
class UserPreferences extends Equatable {
  final String measurementUnit; // 'metric' or 'imperial'
  final String themeMode; // 'light', 'dark', 'system'
  final String languageCode;
  final bool notificationsEnabled;
  final bool analyticsEnabled;
  final String arQuality; // 'low', 'medium', 'high', 'auto'

  const UserPreferences({
    this.measurementUnit = 'metric',
    this.themeMode = 'system',
    this.languageCode = 'en',
    this.notificationsEnabled = true,
    this.analyticsEnabled = true,
    this.arQuality = 'auto',
  });

  UserPreferences copyWith({
    String? measurementUnit,
    String? themeMode,
    String? languageCode,
    bool? notificationsEnabled,
    bool? analyticsEnabled,
    String? arQuality,
  }) {
    return UserPreferences(
      measurementUnit: measurementUnit ?? this.measurementUnit,
      themeMode: themeMode ?? this.themeMode,
      languageCode: languageCode ?? this.languageCode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      analyticsEnabled: analyticsEnabled ?? this.analyticsEnabled,
      arQuality: arQuality ?? this.arQuality,
    );
  }

  @override
  List<Object?> get props => [
        measurementUnit,
        themeMode,
        languageCode,
        notificationsEnabled,
        analyticsEnabled,
        arQuality,
      ];
}

/// User statistics
class UserStats extends Equatable {
  final int totalScans;
  final int totalProjects;
  final int totalPurchases;
  final double totalSpent;

  const UserStats({
    this.totalScans = 0,
    this.totalProjects = 0,
    this.totalPurchases = 0,
    this.totalSpent = 0.0,
  });

  @override
  List<Object?> get props => [totalScans, totalProjects, totalPurchases, totalSpent];
}
