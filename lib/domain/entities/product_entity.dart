import 'package:equatable/equatable.dart';

/// Product category enum
enum ProductCategory {
  sofa,
  chair,
  table,
  bed,
  storage,
  lighting,
  decor,
  outdoor,
  office,
  other,
}

/// Product entity for furniture items
class ProductEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final ProductCategory category;
  final String brandId;
  final String brandName;
  final double price;
  final double? discountedPrice;
  final List<String> imageUrls;
  final String? modelUrl; // 3D model URL (.glb/.gltf)
  final ProductDimensions dimensions;
  final List<ProductVariant> variants;
  final List<String> tags;
  final double rating;
  final int reviewCount;
  final bool inStock;
  final int stockQuantity;
  final String? sku;
  final DateTime createdAt;
  final bool isFeatured;
  final bool isNew;

  const ProductEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.brandId,
    required this.brandName,
    required this.price,
    this.discountedPrice,
    required this.imageUrls,
    this.modelUrl,
    required this.dimensions,
    this.variants = const [],
    this.tags = const [],
    this.rating = 0.0,
    this.reviewCount = 0,
    this.inStock = true,
    this.stockQuantity = 0,
    this.sku,
    required this.createdAt,
    this.isFeatured = false,
    this.isNew = false,
  });

  /// Current price considering discount
  double get currentPrice => discountedPrice ?? price;

  /// Discount percentage
  int get discountPercentage {
    if (discountedPrice == null || discountedPrice! >= price) return 0;
    return ((1 - discountedPrice! / price) * 100).round();
  }

  /// Check if product has 3D model
  bool get hasModel => modelUrl != null && modelUrl!.isNotEmpty;

  /// Primary image
  String get primaryImage => imageUrls.isNotEmpty ? imageUrls.first : '';

  ProductEntity copyWith({
    String? id,
    String? name,
    String? description,
    ProductCategory? category,
    String? brandId,
    String? brandName,
    double? price,
    double? discountedPrice,
    List<String>? imageUrls,
    String? modelUrl,
    ProductDimensions? dimensions,
    List<ProductVariant>? variants,
    List<String>? tags,
    double? rating,
    int? reviewCount,
    bool? inStock,
    int? stockQuantity,
    String? sku,
    DateTime? createdAt,
    bool? isFeatured,
    bool? isNew,
  }) {
    return ProductEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      brandId: brandId ?? this.brandId,
      brandName: brandName ?? this.brandName,
      price: price ?? this.price,
      discountedPrice: discountedPrice ?? this.discountedPrice,
      imageUrls: imageUrls ?? this.imageUrls,
      modelUrl: modelUrl ?? this.modelUrl,
      dimensions: dimensions ?? this.dimensions,
      variants: variants ?? this.variants,
      tags: tags ?? this.tags,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      inStock: inStock ?? this.inStock,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      sku: sku ?? this.sku,
      createdAt: createdAt ?? this.createdAt,
      isFeatured: isFeatured ?? this.isFeatured,
      isNew: isNew ?? this.isNew,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        category,
        brandId,
        brandName,
        price,
        discountedPrice,
        imageUrls,
        modelUrl,
        dimensions,
        variants,
        tags,
        rating,
        reviewCount,
        inStock,
        stockQuantity,
        sku,
        createdAt,
        isFeatured,
        isNew,
      ];
}

/// Product dimensions in centimeters
class ProductDimensions extends Equatable {
  final double width;
  final double height;
  final double depth;
  final double? weight; // in kg

  const ProductDimensions({
    required this.width,
    required this.height,
    required this.depth,
    this.weight,
  });

  /// Volume in cubic meters
  double get volumeM3 => (width * height * depth) / 1000000;

  /// Formatted dimensions string
  String get formatted => '${width.toStringAsFixed(0)} × ${height.toStringAsFixed(0)} × ${depth.toStringAsFixed(0)} cm';

  @override
  List<Object?> get props => [width, height, depth, weight];
}

/// Product variant (color, material, etc.)
class ProductVariant extends Equatable {
  final String id;
  final String name;
  final String type; // 'color', 'material', 'size'
  final String value;
  final String? imageUrl;
  final String? modelUrl;
  final double? priceModifier;
  final bool inStock;

  const ProductVariant({
    required this.id,
    required this.name,
    required this.type,
    required this.value,
    this.imageUrl,
    this.modelUrl,
    this.priceModifier,
    this.inStock = true,
  });

  @override
  List<Object?> get props => [id, name, type, value, imageUrl, modelUrl, priceModifier, inStock];
}
