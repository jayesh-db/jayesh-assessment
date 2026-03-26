import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class ProductController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const String _collectionName = 'products';

  Stream<QuerySnapshot> fetchProductsStream() {
    print('setting up the products stream listeners');
    return _firestore
        .collection(_collectionName)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> addProduct(
    String name,
    double price,
    String description,
    BuildContext context,
  ) async {
    print('adding new product: $name for \$$price');
    try {
      await _firestore.collection(_collectionName).add({
        'name': name,
        'price': price,
        'description': description,
        'createdAt': FieldValue.serverTimestamp(),
      });

      print('product added successfully to firestore');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Success: Product added successfully!')),
        );
      }
    } catch (e) {
      print('yikes, adding product failed: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: Failed to add product: $e')),
        );
      }
    }
  }

  Future<void> deleteProduct(String documentId, BuildContext context) async {
    print('attempting to delete product id: $documentId');
    try {
      await _firestore.collection(_collectionName).doc(documentId).delete();
      print('product deleted without a hitch');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Deleted: Product successfully removed from database.',
            ),
          ),
        );
      }
    } catch (e) {
      print('could not delete product: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: Failed to delete product: $e')),
        );
      }
    }
  }
}
