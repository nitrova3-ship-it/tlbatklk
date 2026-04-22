import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'models.dart';

class ApiService {
  static const String baseUrl = 'https://saas.abrajgt.com/api';

  final http.Client _client;
  ApiService({http.Client? client}) : _client = client ?? http.Client();

  bool _toBool(dynamic v, {bool defaultValue = true}) {
    if (v == null) return defaultValue;
    if (v is bool) return v;
    if (v is num) return v == 1;
    if (v is String) {
      if (v == '1' || v.toLowerCase() == 'true') return true;
      if (v == '0' || v.toLowerCase() == 'false') return false;
    }
    return defaultValue;
  }

  Future<List<Activity>> fetchActivities() async {
    final res = await _client.get(Uri.parse('$baseUrl/activities'), headers: _headers());
    _ensureOk(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final list = (data['data'] as List? ?? [])
        .map((e) => Activity(
              id: e['id'].toString(),
              type: (e['type'] ?? '').toString(),
              name: (e['name'] ?? '').toString(),
              image: e['image']?.toString(),
            ))
        .toList();
    return list;
  }

  Future<List<Restaurant>> fetchRestaurants({String? activityId}) async {
    final uri = Uri.parse('$baseUrl/restaurants').replace(queryParameters: {
      if (activityId != null) 'activity_id': activityId,
    });
    final res = await _client.get(uri, headers: _headers());
    _ensureOk(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final list = (data['data'] as List? ?? []);
    return List.generate(list.length, (i) {
      final e = list[i] as Map<String, dynamic>;
      return Restaurant(
        id: e['id'].toString(),
        name: (e['name'] ?? '').toString(),
        cuisine: (e['address'] ?? 'مطعم').toString(),
        emoji: _restaurantEmoji(i),
        bgColor: _restaurantColor(i),
        rating: (e['rating'] as num?)?.toDouble() ?? 0,
        reviewCount: (e['rating_count'] as num?)?.toInt() ?? 0,
        deliveryTime: (e['delivery_time'] as num?)?.toInt() ?? 0,
        deliveryFee: (e['delivery_fee'] as num?)?.toDouble() ?? 0,
        minimumOrder: (e['minimum_order'] as num?)?.toDouble() ?? 0,
        categories: const [],
        isOpen: _toBool(e['is_open']),
        tags: const [],
        image: e['image']?.toString(),
        address: e['address']?.toString(),
        openTime: e['open_time']?.toString(),
        closeTime: e['close_time']?.toString(),
      );
    });
  }

  Future<Restaurant> fetchRestaurantDetail(String id) async {
    final res = await _client.get(Uri.parse('$baseUrl/restaurants/$id'), headers: _headers());
    _ensureOk(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final r = data['data'] as Map<String, dynamic>;
    final categoriesRaw = (r['categories'] as List? ?? []);
    final itemsRaw = (r['items'] as List? ?? []);

    final itemsByCategory = <String, List<MenuItem>>{};
    for (final item in itemsRaw) {
      final m = item as Map<String, dynamic>;
      final catId = m['category_id']?.toString() ?? 'uncat';
      itemsByCategory.putIfAbsent(catId, () => []);
      itemsByCategory[catId]!.add(MenuItem(
        id: m['id'].toString(),
        name: (m['name'] ?? '').toString(),
        description: (m['description'] ?? '').toString(),
        price: (m['price'] as num?)?.toDouble() ?? 0,
        emoji: '🍽️',
        image: m['image']?.toString(),
      ));
    }

    List<RestaurantCategory> categories = categoriesRaw.map((c) {
      final cat = c as Map<String, dynamic>;
      final catId = cat['id'].toString();
      return RestaurantCategory(
        id: catId,
        name: (cat['name'] ?? '').toString(),
        items: itemsByCategory[catId] ?? [],
      );
    }).toList();

    if (categories.isEmpty && itemsByCategory.isNotEmpty) {
      categories = [
        RestaurantCategory(id: 'all', name: 'الأصناف', items: itemsByCategory.values.expand((e) => e).toList()),
      ];
    }
    if (categories.isEmpty) {
      categories = [
        const RestaurantCategory(id: 'empty', name: 'القائمة', items: []),
      ];
    }

    return Restaurant(
      id: r['id'].toString(),
      name: (r['name'] ?? '').toString(),
      cuisine: (r['address'] ?? 'مطعم').toString(),
      emoji: '🍽️',
      bgColor: '#FF8C42',
      rating: (r['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (r['rating_count'] as num?)?.toInt() ?? 0,
      deliveryTime: (r['delivery_time'] as num?)?.toInt() ?? 0,
      deliveryFee: (r['delivery_fee'] as num?)?.toDouble() ?? 0,
      minimumOrder: (r['minimum_order'] as num?)?.toDouble() ?? 0,
      categories: categories,
      isOpen: _toBool(r['is_open']),
      tags: const [],
      image: r['image']?.toString(),
      address: r['address']?.toString(),
      openTime: r['open_time']?.toString(),
      closeTime: r['close_time']?.toString(),
    );
  }

  Future<List<SupermarketCategory>> fetchSupermarketCategories(String activityId) async {
    final catsRes = await _client.get(Uri.parse('$baseUrl/supermarkets/$activityId/categories'), headers: _headers());
    _ensureOk(catsRes);
    final catsData = jsonDecode(catsRes.body) as Map<String, dynamic>;
    final cats = (catsData['data'] as List? ?? []);

    final prodRes = await _client.get(Uri.parse('$baseUrl/supermarkets/$activityId/products'), headers: _headers());
    _ensureOk(prodRes);
    final prodData = jsonDecode(prodRes.body) as Map<String, dynamic>;
    final products = (prodData['data'] as List? ?? []);

    final productsByCategory = <String, List<Product>>{};
    for (final p in products) {
      final m = p as Map<String, dynamic>;
      final catId = m['category_id']?.toString() ?? 'uncat';
      productsByCategory.putIfAbsent(catId, () => []);
      productsByCategory[catId]!.add(Product(
        id: m['id'].toString(),
        name: (m['name'] ?? '').toString(),
        price: (m['price'] as num?)?.toDouble() ?? 0,
        emoji: '🧺',
        unit: 'وحدة',
        description: m['description']?.toString(),
        image: m['image']?.toString(),
      ));
    }

    return List.generate(cats.length, (i) {
      final cat = cats[i] as Map<String, dynamic>;
      final children = (cat['children'] as List? ?? []);
      final subcategories = children.map((child) {
        final c = child as Map<String, dynamic>;
        final childId = c['id'].toString();
        return SupermarketSubcategory(
          id: childId,
          name: (c['name'] ?? '').toString(),
          products: productsByCategory[childId] ?? [],
        );
      }).toList();

      if (subcategories.isEmpty) {
        final fallbackId = cat['id'].toString();
        subcategories.add(SupermarketSubcategory(
          id: fallbackId,
          name: (cat['name'] ?? '').toString(),
          products: productsByCategory[fallbackId] ?? [],
        ));
      }

      return SupermarketCategory(
        id: cat['id'].toString(),
        name: (cat['name'] ?? '').toString(),
        emoji: '🛒',
        color: _supermarketColors[i % _supermarketColors.length],
        subcategories: subcategories,
      );
    });
  }

  Future<Map<String, dynamic>> login({required String login, required String password}) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/login'),
      headers: _headers(),
      body: jsonEncode({'login': login, 'password': password}),
    );
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/register'),
      headers: _headers(),
      body: jsonEncode({'name': name, 'phone': phone, 'email': email, 'password': password}),
    );
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateProfile({
    required String token,
    required String name,
    required String phone,
    required String address,
  }) async {
    final res = await _client.put(
      Uri.parse('$baseUrl/me'),
      headers: _headers(token: token),
      body: jsonEncode({'name': name, 'phone': phone, 'address': address}),
    );
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> fetchFavorites(String token) async {
    final res = await _client.get(Uri.parse('$baseUrl/favorites'), headers: _headers(token: token));
    _ensureOk(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return List<Map<String, dynamic>>.from(data['data'] ?? []);
  }

  Future<Map<String, dynamic>> addFavorite(String token, String restaurantId) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/favorites'),
      headers: _headers(token: token),
      body: jsonEncode({'restaurant_id': restaurantId}),
    );
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<void> removeFavorite(String token, String favoriteId) async {
    final res = await _client.delete(
      Uri.parse('$baseUrl/favorites/$favoriteId'),
      headers: _headers(token: token),
    );
    _ensureOk(res);
  }

  Future<List<Map<String, dynamic>>> fetchAddresses(String token) async {
    final res = await _client.get(Uri.parse('$baseUrl/addresses'), headers: _headers(token: token));
    _ensureOk(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return List<Map<String, dynamic>>.from(data['data'] ?? []);
  }

  Future<Map<String, dynamic>> addAddress(String token, Map<String, dynamic> payload) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/addresses'),
      headers: _headers(token: token),
      body: jsonEncode(payload),
    );
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateAddress(String token, String id, Map<String, dynamic> payload) async {
    final res = await _client.put(
      Uri.parse('$baseUrl/addresses/$id'),
      headers: _headers(token: token),
      body: jsonEncode(payload),
    );
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<void> deleteAddress(String token, String id) async {
    final res = await _client.delete(
      Uri.parse('$baseUrl/addresses/$id'),
      headers: _headers(token: token),
    );
    _ensureOk(res);
  }

  Future<List<Map<String, dynamic>>> fetchPaymentMethods(String token) async {
    final res = await _client.get(Uri.parse('$baseUrl/payment-methods'), headers: _headers(token: token));
    _ensureOk(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return List<Map<String, dynamic>>.from(data['data'] ?? []);
  }

  Future<Map<String, dynamic>> addPaymentMethod(String token, Map<String, dynamic> payload) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/payment-methods'),
      headers: _headers(token: token),
      body: jsonEncode(payload),
    );
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updatePaymentMethod(String token, String id, Map<String, dynamic> payload) async {
    final res = await _client.put(
      Uri.parse('$baseUrl/payment-methods/$id'),
      headers: _headers(token: token),
      body: jsonEncode(payload),
    );
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<void> deletePaymentMethod(String token, String id) async {
    final res = await _client.delete(
      Uri.parse('$baseUrl/payment-methods/$id'),
      headers: _headers(token: token),
    );
    _ensureOk(res);
  }

  Future<void> updateFcmToken(String token, String fcmToken) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/me/fcm-token'),
      headers: _headers(token: token),
      body: jsonEncode({'token': fcmToken}),
    );
    _ensureOk(res);
  }

  Future<List<Map<String, dynamic>>> fetchNotifications(String token) async {
    final res = await _client.get(Uri.parse('$baseUrl/notifications'), headers: _headers(token: token));
    _ensureOk(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return List<Map<String, dynamic>>.from(data['data'] ?? []);
  }

  Future<void> markNotificationsRead(String token) async {
    final res = await _client.post(Uri.parse('$baseUrl/notifications/read'), headers: _headers(token: token));
    _ensureOk(res);
  }

  Future<void> clearNotifications(String token) async {
    final res = await _client.delete(Uri.parse('$baseUrl/notifications'), headers: _headers(token: token));
    _ensureOk(res);
  }

  Future<List<Map<String, dynamic>>> fetchSliders(String position) async {
    final uri = Uri.parse('$baseUrl/sliders').replace(queryParameters: {'position': position});
    final res = await _client.get(uri, headers: _headers());
    _ensureOk(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return List<Map<String, dynamic>>.from(data['data'] ?? []);
  }

  Future<Map<String, dynamic>> fetchOrders(String token, {String? status, String? type, int page = 1, int perPage = 10}) async {
    final uri = Uri.parse('$baseUrl/orders').replace(queryParameters: {
      'page': page.toString(),
      'per_page': perPage.toString(),
      if (status != null && status.isNotEmpty) 'status': status,
      if (type != null && type.isNotEmpty) 'activity_type': type,
    });
    final res = await _client.get(uri, headers: _headers(token: token));
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> createPharmacyOrder({
    required String token,
    required String customerName,
    required String phone,
    String? address,
    String? addressLabel,
    String? addressLandmark,
    String? addressPhone,
    String? addressPhoneAlt,
    String? addressNote,
    String? paymentType,
    String? paymentName,
    String? paymentNumber,
    String? notes,
    File? prescriptionImage,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/pharmacy/orders'));
    request.headers.addAll({
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    });
    request.fields['customer_name'] = customerName;
    request.fields['phone'] = phone;
    if (address != null) request.fields['address'] = address;
    if (addressLabel != null) request.fields['address_label'] = addressLabel;
    if (addressLandmark != null) request.fields['address_landmark'] = addressLandmark;
    if (addressPhone != null) request.fields['address_phone'] = addressPhone;
    if (addressPhoneAlt != null) request.fields['address_phone_alt'] = addressPhoneAlt;
    if (addressNote != null) request.fields['address_note'] = addressNote;
    if (paymentType != null) request.fields['payment_type'] = paymentType;
    if (paymentName != null) request.fields['payment_name'] = paymentName;
    if (paymentNumber != null) request.fields['payment_number'] = paymentNumber;
    if (notes != null && notes.isNotEmpty) request.fields['notes'] = notes;
    if (prescriptionImage != null) {
      request.files.add(await http.MultipartFile.fromPath('prescription_image', prescriptionImage.path));
    }

    final streamed = await request.send();
    final res = await http.Response.fromStream(streamed);
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }


  Future<Map<String, dynamic>> applyCoupon({
    required String token,
    required String code,
    required double subtotal,
    required String activityType,
    String? restaurantId,
  }) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/coupons/apply'),
      headers: _headers(token: token),
      body: jsonEncode({
        'code': code,
        'subtotal': subtotal,
        'activity_type': activityType,
        'restaurant_id': restaurantId,
      }),
    );
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> rateOrder({
    required String token,
    required String orderId,
    required int orderRating,
    String? comment,
  }) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/orders/$orderId/rating'),
      headers: _headers(token: token),
      body: jsonEncode({
        'order_rating': orderRating,
        'comment': comment,
      }),
    );
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> rateDirectoryStore({
    required String token,
    required String storeId,
    required int rating,
    String? comment,
  }) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/directory/stores/$storeId/rating'),
      headers: _headers(token: token),
      body: jsonEncode({
        'rating': rating,
        'comment': comment,
      }),
    );
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> fetchRestaurantRatings(String restaurantId, String? token) async {
    final res = await _client.get(
      Uri.parse('$baseUrl/restaurants/$restaurantId/ratings'),
      headers: _headers(token: token),
    );
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> fetchDirectoryStoreRatings(String storeId, String? token) async {
    final res = await _client.get(
      Uri.parse('$baseUrl/directory/stores/$storeId/ratings'),
      headers: _headers(token: token),
    );
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> cancelOrder(String token, String orderId, {String? reason}) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/orders/$orderId/cancel'),
      headers: _headers(token: token),
      body: jsonEncode({if (reason != null && reason.isNotEmpty) 'reason': reason}),
    );
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }


  Future<List<Map<String, dynamic>>> fetchDirectoryCategories() async {
    final res = await _client.get(Uri.parse('$baseUrl/directory/categories'), headers: _headers());
    _ensureOk(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return List<Map<String, dynamic>>.from(data['data'] ?? []);
  }

  Future<List<Map<String, dynamic>>> fetchDirectoryStores(String categoryId) async {
    final uri = Uri.parse('$baseUrl/directory/stores').replace(queryParameters: {'category_id': categoryId});
    final res = await _client.get(uri, headers: _headers());
    _ensureOk(res);
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return List<Map<String, dynamic>>.from(data['data'] ?? []);
  }

  Future<Map<String, dynamic>> createOrder(String token, Map<String, dynamic> payload) async {
    final res = await _client.post(
      Uri.parse('$baseUrl/orders'),
      headers: _headers(token: token),
      body: jsonEncode(payload),
    );
    _ensureOk(res);
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  // support chat removed

  Map<String, String> _headers({String? token}) => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  void _ensureOk(http.Response res) {
    if (res.statusCode >= 200 && res.statusCode < 300) return;
    throw Exception('API error: ${res.statusCode} ${res.body}');
  }

  String _restaurantEmoji(int i) {
    const list = ['🍖', '🍕', '🍔', '🍱', '🍯', '🥗', '🍗'];
    return list[i % list.length];
  }

  String _restaurantColor(int i) {
    const list = ['#FF8C42', '#D63031', '#FDCB6E', '#6C63FF', '#00B894', '#5E35B1', '#FF9A3C'];
    return list[i % list.length];
  }

  static const List<Color> _supermarketColors = [
    Color(0xFFFF6000),
    Color(0xFF5E35B1),
    Color(0xFF00897B),
    Color(0xFFD81B60),
    Color(0xFFF9A825),
    Color(0xFF1565C0),
  ];
}
