class Product {
  final String storeName;
  final String productName;
  final String price;
  final String barcode;
  final int copyLength;

  Product({
    required this.storeName,
    required this.productName,
    required this.price,
    required this.barcode,
    this.copyLength = 1,
  });

  // Convert Product -> Map (for Firebase/JSON)
  Map<String, dynamic> toMap() {
    return {
      'storeName': storeName,
      'productName': productName,
      'price': price,
      'barcode': barcode,
    };
  }

  // Create Product from Map (Firebase/JSON)
  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      storeName: map['storeName'] ?? '',
      productName: map['productName'] ?? '',
      price: map['price'] ?? '',
      barcode: map['barcode'] ?? '',
    );
  }

  // Optional: for debugging
  @override
  String toString() {
    return 'Product(storeName: $storeName, productName: $productName, price: $price, barcode: $barcode, copyLength: $copyLength)';
  }
}
