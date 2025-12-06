import 'package:dartz/dartz.dart';
import '../../core/utils/failure.dart';
import '../entities/product_entity.dart';

abstract class CatalogRepository {
  Future<Either<Failure, List<ProductEntity>>> getFeaturedProducts();
  Future<Either<Failure, List<ProductEntity>>> getProductsByCategory(ProductCategory category, {int page = 1});
  Future<Either<Failure, ProductEntity>> getProductById(String id);
  Future<Either<Failure, List<ProductEntity>>> searchProducts(String query, {int page = 1});
  Future<Either<Failure, List<String>>> getCategories();
}
