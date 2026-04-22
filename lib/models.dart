import 'package:flutter/material.dart';

// ==================== USER ====================
class User {
  final String id;
  final String name;
  final String phone;
  final String email;
  String address;

  User({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    this.address = '',
  });
}

// ==================== ACTIVITY ====================
class Activity {
  final String id;
  final String type;
  final String name;
  final String? image;

  Activity({
    required this.id,
    required this.type,
    required this.name,
    this.image,
  });
}

// ==================== RESTAURANT ====================
class Restaurant {
  final String id;
  final String name;
  final String cuisine;
  final String emoji;
  final String bgColor;
  final double rating;
  final int reviewCount;
  final int deliveryTime;
  final double deliveryFee;
  final double minimumOrder;
  final List<RestaurantCategory> categories;
  final bool isOpen;
  final List<String> tags;
  final String? image;
  final String? address;
  final String? openTime;
  final String? closeTime;

  const Restaurant({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.emoji,
    required this.bgColor,
    required this.rating,
    required this.reviewCount,
    required this.deliveryTime,
    required this.deliveryFee,
    required this.minimumOrder,
    required this.categories,
    this.isOpen = true,
    this.tags = const [],
    this.image,
    this.address,
    this.openTime,
    this.closeTime,
  });
}

class RestaurantCategory {
  final String id;
  final String name;
  final List<MenuItem> items;

  const RestaurantCategory({
    required this.id,
    required this.name,
    required this.items,
  });
}

class MenuItem {
  final String id;
  final String name;
  final String description;
  final double price;
  final String emoji;
  final bool isPopular;
  final bool isAvailable;
  final String? image;

  const MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.emoji,
    this.isPopular = false,
    this.isAvailable = true,
    this.image,
  });
}

// ==================== SUPERMARKET ====================
class SupermarketCategory {
  final String id;
  final String name;
  final String emoji;
  final Color color;
  final List<SupermarketSubcategory> subcategories;

  const SupermarketCategory({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.subcategories,
  });
}

class SupermarketSubcategory {
  final String id;
  final String name;
  final List<Product> products;

  const SupermarketSubcategory({
    required this.id,
    required this.name,
    required this.products,
  });
}

class Product {
  final String id;
  final String name;
  final double price;
  final String emoji;
  final String unit;
  final bool inStock;
  final double? oldPrice;
  final String? description;
  final String? image;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.emoji,
    required this.unit,
    this.inStock = true,
    this.oldPrice,
    this.description,
    this.image,
  });

  bool get hasDiscount => oldPrice != null && oldPrice! > price;
}

// ==================== CART ====================
class CartItem {
  final String id;
  final String name;
  final double price;
  final String emoji;
  int quantity;
  final String sourceType; // 'restaurant' | 'supermarket'
  final String? sourceName;
  final String? sourceId;
  final int? sourceDeliveryTime;

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    required this.emoji,
    this.quantity = 1,
    required this.sourceType,
    this.sourceName,
    this.sourceId,
    this.sourceDeliveryTime,
  });

  double get subtotal => price * quantity;
}

// ==================== ORDER ====================
class Order {
  final String id;
  final String userId;
  final List<CartItem> items;
  final double total;
  final String status;
  final DateTime createdAt;
  final String address;
  final String sourceType;
  final String? sourceName;
  final String? cancellationReason;
  final String? cancelledBy;

  Order({
    required this.id,
    required this.userId,
    required this.items,
    required this.total,
    required this.status,
    required this.createdAt,
    required this.address,
    required this.sourceType,
    this.sourceName,
    this.cancellationReason,
    this.cancelledBy,
  });
}
