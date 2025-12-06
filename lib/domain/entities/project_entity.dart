import 'package:equatable/equatable.dart';
import 'package:vector_math/vector_math.dart';

/// Room type enum
enum RoomType {
  livingRoom,
  bedroom,
  kitchen,
  bathroom,
  office,
  diningRoom,
  hallway,
  outdoor,
  other,
}

/// Design project entity
class ProjectEntity extends Equatable {
  final String id;
  final String userId;
  final String name;
  final String? description;
  final RoomScan room;
  final List<SceneEntity> scenes;
  final List<PlacedProduct> placedProducts;
  final double totalCost;
  final bool isPublic;
  final List<String> collaboratorIds;
  final String? thumbnailUrl;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> tags;

  const ProjectEntity({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    required this.room,
    this.scenes = const [],
    this.placedProducts = const [],
    this.totalCost = 0.0,
    this.isPublic = false,
    this.collaboratorIds = const [],
    this.thumbnailUrl,
    required this.createdAt,
    required this.updatedAt,
    this.tags = const [],
  });

  int get productCount => placedProducts.length;
  int get sceneCount => scenes.length;

  ProjectEntity copyWith({
    String? id,
    String? userId,
    String? name,
    String? description,
    RoomScan? room,
    List<SceneEntity>? scenes,
    List<PlacedProduct>? placedProducts,
    double? totalCost,
    bool? isPublic,
    List<String>? collaboratorIds,
    String? thumbnailUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? tags,
  }) {
    return ProjectEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      description: description ?? this.description,
      room: room ?? this.room,
      scenes: scenes ?? this.scenes,
      placedProducts: placedProducts ?? this.placedProducts,
      totalCost: totalCost ?? this.totalCost,
      isPublic: isPublic ?? this.isPublic,
      collaboratorIds: collaboratorIds ?? this.collaboratorIds,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      tags: tags ?? this.tags,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        name,
        description,
        room,
        scenes,
        placedProducts,
        totalCost,
        isPublic,
        collaboratorIds,
        thumbnailUrl,
        createdAt,
        updatedAt,
        tags,
      ];
}

/// Room scan data
class RoomScan extends Equatable {
  final String id;
  final String userId;
  final String name;
  final RoomType roomType;
  final RoomDimensions dimensions;
  final String? meshUrl; // 3D mesh file URL
  final String? textureUrl;
  final List<RoomSurface> surfaces;
  final List<RoomOpening> openings; // doors, windows
  final DateTime scannedAt;
  final double accuracy; // 0.0 to 1.0
  final String? thumbnailUrl;

  const RoomScan({
    required this.id,
    required this.userId,
    required this.name,
    required this.roomType,
    required this.dimensions,
    this.meshUrl,
    this.textureUrl,
    this.surfaces = const [],
    this.openings = const [],
    required this.scannedAt,
    this.accuracy = 0.0,
    this.thumbnailUrl,
  });

  double get floorArea => dimensions.width * dimensions.depth / 10000; // in m²
  double get volume => dimensions.width * dimensions.height * dimensions.depth / 1000000; // in m³

  @override
  List<Object?> get props => [
        id,
        userId,
        name,
        roomType,
        dimensions,
        meshUrl,
        textureUrl,
        surfaces,
        openings,
        scannedAt,
        accuracy,
        thumbnailUrl,
      ];
}

/// Room dimensions in centimeters
class RoomDimensions extends Equatable {
  final double width;
  final double height;
  final double depth;

  const RoomDimensions({
    required this.width,
    required this.height,
    required this.depth,
  });

  String get formatted => '${(width / 100).toStringAsFixed(1)}m × ${(depth / 100).toStringAsFixed(1)}m × ${(height / 100).toStringAsFixed(1)}m';

  @override
  List<Object?> get props => [width, height, depth];
}

/// Room surface (wall, floor, ceiling)
class RoomSurface extends Equatable {
  final String id;
  final String type; // 'wall', 'floor', 'ceiling'
  final List<Vector3> vertices;
  final String? materialType;
  final String? color;

  const RoomSurface({
    required this.id,
    required this.type,
    required this.vertices,
    this.materialType,
    this.color,
  });

  @override
  List<Object?> get props => [id, type, vertices, materialType, color];
}

/// Room opening (door, window)
class RoomOpening extends Equatable {
  final String id;
  final String type; // 'door', 'window'
  final Vector3 position;
  final double width;
  final double height;
  final String? wallId;

  const RoomOpening({
    required this.id,
    required this.type,
    required this.position,
    required this.width,
    required this.height,
    this.wallId,
  });

  @override
  List<Object?> get props => [id, type, position, width, height, wallId];
}

/// Scene/arrangement within a project
class SceneEntity extends Equatable {
  final String id;
  final String name;
  final List<PlacedProduct> products;
  final String? thumbnailUrl;
  final DateTime createdAt;
  final bool isDefault;

  const SceneEntity({
    required this.id,
    required this.name,
    this.products = const [],
    this.thumbnailUrl,
    required this.createdAt,
    this.isDefault = false,
  });

  @override
  List<Object?> get props => [id, name, products, thumbnailUrl, createdAt, isDefault];
}

/// Placed product in AR scene
class PlacedProduct extends Equatable {
  final String id;
  final String productId;
  final String productName;
  final String? variantId;
  final Vector3 position;
  final Vector3 rotation; // Euler angles in radians
  final double scale;
  final String? modelUrl;
  final double price;

  const PlacedProduct({
    required this.id,
    required this.productId,
    required this.productName,
    this.variantId,
    required this.position,
    required this.rotation,
    this.scale = 1.0,
    this.modelUrl,
    required this.price,
  });

  PlacedProduct copyWith({
    String? id,
    String? productId,
    String? productName,
    String? variantId,
    Vector3? position,
    Vector3? rotation,
    double? scale,
    String? modelUrl,
    double? price,
  }) {
    return PlacedProduct(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      variantId: variantId ?? this.variantId,
      position: position ?? this.position,
      rotation: rotation ?? this.rotation,
      scale: scale ?? this.scale,
      modelUrl: modelUrl ?? this.modelUrl,
      price: price ?? this.price,
    );
  }

  @override
  List<Object?> get props => [
        id,
        productId,
        productName,
        variantId,
        position,
        rotation,
        scale,
        modelUrl,
        price,
      ];
}
