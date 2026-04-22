import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';
import 'api_service.dart';

// ==================== AUTH PROVIDER ====================
class AuthProvider extends ChangeNotifier {
  static const _prefsUserKey = 'auth_user';
  static const _prefsTokenKey = 'auth_token';

  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  String? _token;
  final ApiService _api = ApiService();

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;
  String? get errorMessage => _errorMessage;
  String? get token => _token;

  Future<void> loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_prefsUserKey);
    final token = prefs.getString(_prefsTokenKey);
    if (userJson != null && token != null) {
      try {
        final data = jsonDecode(userJson) as Map<String, dynamic>;
        _currentUser = User(
          id: data['id'].toString(),
          name: (data['name'] ?? '').toString(),
          phone: (data['phone'] ?? '').toString(),
          email: (data['email'] ?? '').toString(),
          address: (data['address'] ?? '').toString(),
        );
        _token = token;
        notifyListeners();
      } catch (_) {
        // ignore parse errors
      }
    }
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (_currentUser != null && _token != null) {
      final data = {
        'id': _currentUser!.id,
        'name': _currentUser!.name,
        'phone': _currentUser!.phone,
        'email': _currentUser!.email,
        'address': _currentUser!.address,
      };
      await prefs.setString(_prefsUserKey, jsonEncode(data));
      await prefs.setString(_prefsTokenKey, _token!);
    }
  }

  Future<void> _clearPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsUserKey);
    await prefs.remove(_prefsTokenKey);
  }

  String? _fcmToken;

  Future<void> setFcmToken(String token) async {
    _fcmToken = token;
    if (_token != null) {
      try { await _api.updateFcmToken(_token!, token); } catch (_) {}
    }
  }

  Future<bool> login(String phoneOrEmail, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _api.login(login: phoneOrEmail, password: password);
      final user = res['user'] as Map<String, dynamic>;
      _token = res['token']?.toString();
      _currentUser = User(
        id: user['id'].toString(),
        name: (user['name'] ?? '').toString(),
        phone: (user['phone'] ?? '').toString(),
        email: (user['email'] ?? '').toString(),
        address: (user['address'] ?? '').toString(),
      );
      await _saveToPrefs();
      if (_fcmToken != null) {
        try { await _api.updateFcmToken(_token!, _fcmToken!); } catch (_) {}
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'بيانات الدخول غير صحيحة';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _api.register(name: name, phone: phone, email: email, password: password);
      final user = res['user'] as Map<String, dynamic>;
      _token = res['token']?.toString();
      _currentUser = User(
        id: user['id'].toString(),
        name: (user['name'] ?? '').toString(),
        phone: (user['phone'] ?? '').toString(),
        email: (user['email'] ?? '').toString(),
        address: (user['address'] ?? '').toString(),
      );
      await _saveToPrefs();
      if (_fcmToken != null) {
        try { await _api.updateFcmToken(_token!, _fcmToken!); } catch (_) {}
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'حصل خطأ أثناء التسجيل';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile({
    required String name,
    required String phone,
    required String address,
  }) async {
    if (_token == null) return false;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await _api.updateProfile(token: _token!, name: name, phone: phone, address: address);
      final user = res['user'] as Map<String, dynamic>;
      _currentUser = User(
        id: user['id'].toString(),
        name: (user['name'] ?? '').toString(),
        phone: (user['phone'] ?? '').toString(),
        email: (user['email'] ?? '').toString(),
        address: (user['address'] ?? '').toString(),
      );
      await _saveToPrefs();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'حصل خطأ أثناء تحديث البيانات';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _currentUser = null;
    _token = null;
    _clearPrefs();
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

// ==================== CART PROVIDER ====================
class CartProvider extends ChangeNotifier {
  static const _prefsCartKey = 'cart_items';
  static const _prefsCartMetaKey = 'cart_meta';

  final List<CartItem> _items = [];
  String? _sourceType;
  String? _sourceName;
  String? _sourceId;
  int? _sourceDeliveryTime;

  List<CartItem> get items => List.unmodifiable(_items);
  String? get sourceType => _sourceType;
  String? get sourceName => _sourceName;
  String? get sourceId => _sourceId;
  int? get sourceDeliveryTime => _sourceDeliveryTime;

  bool get isEmpty => _items.isEmpty;

  int get itemCount => _items.fold(0, (sum, i) => sum + i.quantity);

  double get subtotal => _items.fold(0.0, (sum, i) => sum + i.subtotal);

  double get deliveryFee => isEmpty ? 0.0 : 15.0;

  double get total => subtotal + deliveryFee;

  // Check if item exists in cart
  int getQuantity(String id) {
    final index = _items.indexWhere((i) => i.id == id);
    return index >= 0 ? _items[index].quantity : 0;
  }

  bool conflictsWith(String sourceType) {
    return !isEmpty && _sourceType != null && _sourceType != sourceType;
  }

  void addItem(CartItem newItem) {
    // If from different source, clear cart first
    if (_sourceType != null && _sourceType != newItem.sourceType) {
      _items.clear();
    }

    _sourceType = newItem.sourceType;
    _sourceName = newItem.sourceName;
    _sourceId = newItem.sourceId;
    _sourceDeliveryTime = newItem.sourceDeliveryTime;

    final index = _items.indexWhere((i) => i.id == newItem.id);
    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(CartItem(
        id: newItem.id,
        name: newItem.name,
        price: newItem.price,
        emoji: newItem.emoji,
        quantity: 1,
        sourceType: newItem.sourceType,
        sourceName: newItem.sourceName,
        sourceId: newItem.sourceId,
        sourceDeliveryTime: newItem.sourceDeliveryTime,
      ));
    }
    _persist();
    notifyListeners();
  }

  void decrementItem(String id) {
    final index = _items.indexWhere((i) => i.id == id);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
    }
    _checkEmpty();
    _persist();
    notifyListeners();
  }

  void removeItem(String id) {
    _items.removeWhere((i) => i.id == id);
    _checkEmpty();
    _persist();
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _sourceType = null;
    _sourceName = null;
    _sourceId = null;
    _sourceDeliveryTime = null;
    _persist(clear: true);
    notifyListeners();
  }

  void _checkEmpty() {
    if (_items.isEmpty) {
      _sourceType = null;
      _sourceName = null;
      _sourceId = null;
      _sourceDeliveryTime = null;
    }
  }

  Future<void> loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final itemsJson = prefs.getString(_prefsCartKey);
    final metaJson = prefs.getString(_prefsCartMetaKey);
    if (itemsJson != null) {
      try {
        final list = (jsonDecode(itemsJson) as List).cast<Map<String, dynamic>>();
        _items
          ..clear()
          ..addAll(list.map((e) => CartItem(
                id: e['id'].toString(),
                name: (e['name'] ?? '').toString(),
                price: (e['price'] as num?)?.toDouble() ?? 0,
                emoji: (e['emoji'] ?? '🛒').toString(),
                quantity: (e['quantity'] as num?)?.toInt() ?? 1,
                sourceType: (e['sourceType'] ?? 'unknown').toString(),
                sourceName: e['sourceName']?.toString(),
                sourceId: e['sourceId']?.toString(),
                sourceDeliveryTime: (e['sourceDeliveryTime'] as num?)?.toInt(),
              )));
      } catch (_) {
        // ignore
      }
    }
    if (metaJson != null) {
      try {
        final meta = jsonDecode(metaJson) as Map<String, dynamic>;
        _sourceType = meta['sourceType']?.toString();
        _sourceName = meta['sourceName']?.toString();
        _sourceId = meta['sourceId']?.toString();
        _sourceDeliveryTime = (meta['sourceDeliveryTime'] as num?)?.toInt();
      } catch (_) {
        // ignore
      }
    }
    notifyListeners();
  }

  Future<void> _persist({bool clear = false}) async {
    final prefs = await SharedPreferences.getInstance();
    if (clear || _items.isEmpty) {
      await prefs.remove(_prefsCartKey);
      await prefs.remove(_prefsCartMetaKey);
      return;
    }
    final items = _items
        .map((i) => {
              'id': i.id,
              'name': i.name,
              'price': i.price,
              'emoji': i.emoji,
              'quantity': i.quantity,
              'sourceType': i.sourceType,
              'sourceName': i.sourceName,
              'sourceId': i.sourceId,
              'sourceDeliveryTime': i.sourceDeliveryTime,
            })
        .toList();
    final meta = {
      'sourceType': _sourceType,
      'sourceName': _sourceName,
      'sourceId': _sourceId,
      'sourceDeliveryTime': _sourceDeliveryTime,
    };
    await prefs.setString(_prefsCartKey, jsonEncode(items));
    await prefs.setString(_prefsCartMetaKey, jsonEncode(meta));
  }
}

// ==================== NOTIFICATIONS PROVIDER ====================
class NotificationsProvider extends ChangeNotifier {
  final List<NotificationItem> _items = [];

  List<NotificationItem> get items => List.unmodifiable(_items);
  int get count => _items.where((e) => !e.seen).length;

  void addLocal(String message, {String title = 'إشعار'}) {
    _items.insert(0, NotificationItem(title: title, body: message));
    _trim();
    notifyListeners();
  }

  void setFromServer(List<NotificationItem> serverItems) {
    final locals = _items.where((e) => e.id == null).toList();
    _items
      ..clear()
      ..addAll(serverItems)
      ..addAll(locals);
    _trim();
    notifyListeners();
  }

  void _trim() {
    if (_items.length > 10) {
      _items.removeRange(10, _items.length);
    }
  }

  void markAllRead() {
    for (final item in _items) {
      item.seen = true;
    }
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

class NotificationItem {
  final String? id;
  final String title;
  final String body;
  bool seen;
  final DateTime? createdAt;

  NotificationItem({
    this.id,
    required this.title,
    required this.body,
    this.seen = false,
    this.createdAt,
  });
}
