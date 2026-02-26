import 'package:haider_store/model/product.dart';
import 'package:haider_store/services/product_service.dart';

class FireStoreMethods {
  static final ProductService _service = ProductService();

  static Future<List<Product>> fetchProducts() {
    return _service.fetchProducts();
  }

  static Future<bool> addProduct(Product product) {
    return _service.addProduct(product);
  }

  static Future<bool> updateProduct(Product product) {
    return _service.updateProduct(product);
  }

  static Future<bool> deleteProduct(String barcode) {
    return _service.deleteProduct(barcode);
  }
}
