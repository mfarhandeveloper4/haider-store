import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:haider_store/model/product.dart';

class ProductService {
  final FirebaseFirestore _firestore;

  ProductService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<List<Product>> fetchProducts() async {
    final snapshot = await _firestore.collection('products').get();
    return snapshot.docs.map((doc) => Product.fromMap(doc.data())).toList();
  }

  Future<bool> addProduct(Product product) async {
    final docRef = _firestore.collection('products').doc(product.barcode);
    final docSnap = await docRef.get();

    if (docSnap.exists) {
      return false;
    }

    await docRef.set(product.toMap());
    return true;
  }

  Future<bool> updateProduct(Product product) async {
    final docRef = _firestore.collection('products').doc(product.barcode);
    final docSnap = await docRef.get();

    if (!docSnap.exists) {
      return false;
    }

    await docRef.update(product.toMap());
    return true;
  }

  Future<bool> deleteProduct(String barcode) async {
    final docRef = _firestore.collection('products').doc(barcode);
    final docSnap = await docRef.get();

    if (!docSnap.exists) {
      return false;
    }

    await docRef.delete();
    return true;
  }
}
