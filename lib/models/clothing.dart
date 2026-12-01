import 'package:cloud_firestore/cloud_firestore.dart';

class Clothing {
  final String id;
  final String title;
  final String category;
  final String size;
  final String brand;
  final double price;
  final String imageUrl;

  Clothing({
    required this.id,
    required this.title,
    required this.category,
    required this.size,
    required this.brand,
    required this.price,
    required this.imageUrl,
  });

  factory Clothing.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Clothing(
      id: doc.id,
      title: d['title'] ?? '',
      category: d['category'] ?? '',
      size: d['size'] ?? '',
      brand: d['brand'] ?? '',
      price: (d['price'] as num?)?.toDouble() ?? 0,
      imageUrl: d['imageUrl'] ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'category': category,
    'size': size,
    'brand': brand,
    'price': price,
    'imageUrl': imageUrl,
  };
}
