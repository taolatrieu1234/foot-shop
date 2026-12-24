import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../models/shoe_model.dart';
import '../models/story_model.dart';
import 'footshop_seed_data.dart';

/// Singleton quản lý SQLite `footshop.db` (hỗ trợ Android, iOS & Windows FFI).
///
/// Gồm 5 bảng:
/// `shoes`, `stories`, `cart_items`, `orders`, `order_items`.
class FootshopDbHelper {
  FootshopDbHelper._();
  static final FootshopDbHelper instance = FootshopDbHelper._();

  static const _dbName = 'footshop.db';
  static const _dbVersion = 5;
  static bool _ffiInitialized = false;

  final FootshopWebStore _webStore = FootshopWebStore();
  Database? _db;

  /// Khởi tạo `sqflite_common_ffi` khi chạy/kiểm thử trên Desktop.
  static void ensurePlatformInitialized() {
    if (_ffiInitialized || kIsWeb) return;
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      _ffiInitialized = true;
    }
  }

  Future<Database> get database async => _db ??= await _initDb();

  Future<Database> _initDb({String? customPath}) async {
    ensurePlatformInitialized();
    final path = customPath ?? join(await getDatabasesPath(), _dbName);
    debugPrint('Footshop SQLite Path: $path');

    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('DROP TABLE IF EXISTS shoe_parts');
    }
    if (oldVersion < 3) {
      await db.execute('DROP TABLE IF EXISTS bird_portraits');
    }
    if (oldVersion < 4) {
      final shoeRows = await db.query('shoes', columns: ['id', 'slug']);
      final idBySlug = {
        for (final row in shoeRows) row['slug'] as String: row['id'] as int,
      };
      await db.delete('stories');
      for (final story in FootshopSeedData.stories(idBySlug)) {
        await db.insert('stories', story.toMap());
      }
    }
    if (oldVersion < 5) {
      await db.execute('DROP TABLE IF EXISTS newsletter_subscribers');
    }
  }

  /// Mở DB tạm trong RAM (hoặc đường dẫn riêng) cho unit test.
  @visibleForTesting
  Future<void> openForTesting({String path = inMemoryDatabasePath}) async {
    await closeForTesting();
    _db = await _initDb(customPath: path);
  }

  @visibleForTesting
  Future<void> closeForTesting() async {
    final current = _db;
    _db = null;
    if (current != null && current.isOpen) {
      await current.close();
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE shoes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        slug TEXT UNIQUE NOT NULL,
        name TEXT NOT NULL,
        short_name TEXT NOT NULL,
        tagline TEXT NOT NULL,
        subtitle TEXT NOT NULL,
        category TEXT NOT NULL,
        price INTEGER NOT NULL,
        accent_color TEXT NOT NULL,
        bg_color TEXT NOT NULL,
        image_path TEXT NOT NULL,
        box_image_path TEXT,
        is_featured INTEGER NOT NULL DEFAULT 0,
        stock INTEGER NOT NULL DEFAULT 20
      )
    ''');

    await db.execute('''
      CREATE TABLE stories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        excerpt TEXT NOT NULL,
        content TEXT NOT NULL,
        image_path TEXT NOT NULL,
        shoe_id INTEGER,
        sort_order INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (shoe_id) REFERENCES shoes (id) ON DELETE SET NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE cart_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        shoe_id INTEGER NOT NULL,
        size TEXT NOT NULL DEFAULT '41',
        quantity INTEGER NOT NULL DEFAULT 1,
        added_at TEXT NOT NULL,
        UNIQUE(shoe_id, size),
        FOREIGN KEY (shoe_id) REFERENCES shoes (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        total_amount INTEGER NOT NULL,
        item_count INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'CONFIRMED',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER NOT NULL,
        shoe_id INTEGER NOT NULL,
        shoe_name TEXT NOT NULL,
        size TEXT NOT NULL,
        unit_price INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE
      )
    ''');

    await _seedInitialData(db);
  }

  Future<void> _seedInitialData(Database db) async {
    final shoeIdBySlug = <String, int>{};
    for (final shoe in FootshopSeedData.shoes) {
      final id = await db.insert('shoes', shoe.toMap());
      shoeIdBySlug[shoe.slug] = id;
    }

    for (final story in FootshopSeedData.stories(shoeIdBySlug)) {
      await db.insert('stories', story.toMap());
    }
  }

  // =========================================================================
  // 1. BẢNG `shoes`
  // =========================================================================

  /// Đọc danh sách giày, hỗ trợ tìm kiếm (`LIKE ?`), lọc loại & lọc nổi bật (`PICK`).
  Future<List<ShoeModel>> getShoes({
    String keyword = '',
    String? category,
    bool featuredOnly = false,
  }) async {
    if (kIsWeb) {
      return _webStore.getShoes(
        keyword: keyword,
        category: category,
        featuredOnly: featuredOnly,
      );
    }
    final db = await database;
    final where = <String>[];
    final args = <Object?>[];

    final q = keyword.trim();
    if (q.isNotEmpty) {
      where.add('(name LIKE ? OR short_name LIKE ? OR subtitle LIKE ?)');
      args.addAll(['%$q%', '%$q%', '%$q%']);
    }
    if (category != null && category.isNotEmpty && category != 'All') {
      where.add('category = ?');
      args.add(category);
    }
    if (featuredOnly) {
      where.add('is_featured = 1');
    }

    final rows = await db.query(
      'shoes',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'id ASC',
    );
    return rows.map(ShoeModel.fromMap).toList();
  }

  Future<ShoeModel?> getShoeById(int id) async {
    if (kIsWeb) return _webStore.getShoeById(id);
    final rows = await (await database).query(
      'shoes',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : ShoeModel.fromMap(rows.first);
  }

  Future<ShoeModel?> getShoeBySlug(String slug) async {
    if (kIsWeb) return _webStore.getShoeBySlug(slug);
    final rows = await (await database).query(
      'shoes',
      where: 'slug = ?',
      whereArgs: [slug],
      limit: 1,
    );
    return rows.isEmpty ? null : ShoeModel.fromMap(rows.first);
  }

  // =========================================================================
  // 2. BẢNG `stories` (trang `STORIES`)
  // =========================================================================

  Future<List<StoryModel>> getStories() async {
    if (kIsWeb) return _webStore.getStories();
    final rows = await (await database).query(
      'stories',
      orderBy: 'sort_order ASC, id ASC',
    );
    return rows.map(StoryModel.fromMap).toList();
  }

  Future<StoryModel?> getStoryById(int id) async {
    if (kIsWeb) return _webStore.getStoryById(id);
    final rows = await (await database).query(
      'stories',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : StoryModel.fromMap(rows.first);
  }

  // =========================================================================
  // 5. BẢNG `cart_items` (giỏ hàng `IN THE BAG`)
  // =========================================================================

  Future<List<CartItemModel>> getCartItems() async {
    if (kIsWeb) return _webStore.getCartItems();
    final rows = await (await database).rawQuery('''
      SELECT c.id, c.shoe_id, c.size, c.quantity, c.added_at,
             s.name AS shoe_name, s.short_name, s.category,
             s.price AS unit_price, s.image_path, s.accent_color
      FROM cart_items c
      INNER JOIN shoes s ON c.shoe_id = s.id
      ORDER BY c.id DESC
    ''');
    return rows.map(CartItemModel.fromJoinMap).toList();
  }

  Future<int> getCartItemCount() async {
    if (kIsWeb) return _webStore.getCartItemCount();
    final res = await (await database).rawQuery(
      'SELECT COALESCE(SUM(quantity), 0) AS total FROM cart_items',
    );
    return (res.first['total'] as int?) ?? 0;
  }

  /// Thêm vào giỏ hàng; nếu trùng `(shoe_id, size)` thì cộng dồn `quantity`.
  Future<void> addToCart({
    required int shoeId,
    String size = '41',
    int quantity = 1,
  }) async {
    if (quantity <= 0) return;
    if (kIsWeb) {
      _webStore.addToCart(shoeId: shoeId, size: size, quantity: quantity);
      return;
    }
    final db = await database;
    await db.transaction((txn) async {
      final existing = await txn.query(
        'cart_items',
        columns: ['id', 'quantity'],
        where: 'shoe_id = ? AND size = ?',
        whereArgs: [shoeId, size],
        limit: 1,
      );

      if (existing.isNotEmpty) {
        final id = existing.first['id'] as int;
        final currentQty = existing.first['quantity'] as int? ?? 1;
        await txn.update(
          'cart_items',
          {'quantity': currentQty + quantity},
          where: 'id = ?',
          whereArgs: [id],
        );
      } else {
        await txn.insert('cart_items', {
          'shoe_id': shoeId,
          'size': size,
          'quantity': quantity,
          'added_at': DateTime.now().toIso8601String(),
        });
      }
    });
  }

  /// Cập nhật số lượng dòng trong giỏ; nếu `<= 0` thì xóa dòng đó.
  Future<void> updateCartQuantity(int cartItemId, int newQty) async {
    if (kIsWeb) {
      _webStore.updateCartQuantity(cartItemId, newQty);
      return;
    }
    final db = await database;
    if (newQty <= 0) {
      await db.delete('cart_items', where: 'id = ?', whereArgs: [cartItemId]);
    } else {
      await db.update(
        'cart_items',
        {'quantity': newQty},
        where: 'id = ?',
        whereArgs: [cartItemId],
      );
    }
  }

  Future<void> removeCartItem(int cartItemId) async {
    if (kIsWeb) {
      _webStore.removeCartItem(cartItemId);
      return;
    }
    await (await database).delete(
      'cart_items',
      where: 'id = ?',
      whereArgs: [cartItemId],
    );
  }

  Future<void> clearCart() async {
    if (kIsWeb) {
      _webStore.clearCart();
      return;
    }
    await (await database).delete('cart_items');
  }

  // =========================================================================
  // 6. BẢNG `orders` & `order_items` (`CHECK OUT` bằng Transaction)
  // =========================================================================

  /// Thực hiện đặt hàng trong 1 giao dịch nguyên tử:
  /// (1) tạo `orders` -> (2) chép sang `order_items` -> (3) xóa sạch `cart_items`.
  Future<OrderModel> checkout() async {
    if (kIsWeb) return _webStore.checkout();
    final db = await database;
    return db.transaction((txn) async {
      final rows = await txn.rawQuery('''
        SELECT c.shoe_id, c.size, c.quantity,
               s.name AS shoe_name, s.price AS unit_price
        FROM cart_items c
        INNER JOIN shoes s ON c.shoe_id = s.id
        ORDER BY c.id ASC
      ''');

      if (rows.isEmpty) {
        throw StateError('Giỏ hàng đang trống, không thể đặt hàng.');
      }

      var totalAmount = 0;
      var itemCount = 0;
      final items = <OrderItemModel>[];

      for (final row in rows) {
        final unitPrice = row['unit_price'] as int;
        final qty = row['quantity'] as int;
        totalAmount += unitPrice * qty;
        itemCount += qty;
        items.add(
          OrderItemModel(
            shoeId: row['shoe_id'] as int,
            shoeName: row['shoe_name'] as String,
            size: row['size'] as String,
            unitPrice: unitPrice,
            quantity: qty,
          ),
        );
      }

      final createdAt = DateTime.now();
      final orderId = await txn.insert('orders', {
        'total_amount': totalAmount,
        'item_count': itemCount,
        'status': 'CONFIRMED',
        'created_at': createdAt.toIso8601String(),
      });

      final persistedItems = <OrderItemModel>[];
      for (final item in items) {
        final itemId = await txn.insert(
          'order_items',
          item.toMap(overrideOrderId: orderId),
        );
        persistedItems.add(
          OrderItemModel(
            id: itemId,
            orderId: orderId,
            shoeId: item.shoeId,
            shoeName: item.shoeName,
            size: item.size,
            unitPrice: item.unitPrice,
            quantity: item.quantity,
          ),
        );
      }

      await txn.delete('cart_items');

      return OrderModel(
        id: orderId,
        totalAmount: totalAmount,
        itemCount: itemCount,
        status: 'CONFIRMED',
        createdAt: createdAt,
        items: persistedItems,
      );
    });
  }

  Future<List<OrderModel>> getOrders() async {
    if (kIsWeb) return _webStore.getOrders();
    final db = await database;
    final orderRows = await db.query('orders', orderBy: 'id DESC');
    final orders = <OrderModel>[];

    for (final row in orderRows) {
      final orderId = row['id'] as int;
      final itemRows = await db.query(
        'order_items',
        where: 'order_id = ?',
        whereArgs: [orderId],
        orderBy: 'id ASC',
      );
      orders.add(
        OrderModel.fromMap(
          row,
          items: itemRows.map(OrderItemModel.fromMap).toList(),
        ),
      );
    }
    return orders;
  }
}

/// Bộ nhớ tạm trong RAM dùng riêng khi chạy trên Chrome/Web (`kIsWeb`),
/// vì `sqflite` / `sqflite_common_ffi` không hỗ trợ SQLite trên trình duyệt.
///
/// Dữ liệu seed được tái sử dụng 100% từ [FootshopSeedData] để test giao diện
/// đầy đủ cả 4 màn hình, lọc, giỏ hàng và `CHECK OUT` trên Chrome.
@visibleForTesting
class FootshopWebStore {
  bool _initialized = false;
  late List<ShoeModel> _shoes;
  late List<StoryModel> _stories;
  final List<CartItemModel> _cart = [];
  final List<OrderModel> _orders = [];
  int _nextCartId = 1;
  int _nextOrderId = 1;
  int _nextOrderItemId = 1;

  void _ensureSeeded() {
    if (_initialized) return;
    _initialized = true;

    _shoes = FootshopSeedData.shoes
        .asMap()
        .entries
        .map((e) => e.value.copyWith(id: e.key + 1))
        .toList();

    final idBySlug = {for (final s in _shoes) s.slug: s.id!};

    _stories = FootshopSeedData.stories(idBySlug)
        .asMap()
        .entries
        .map(
          (e) => StoryModel(
            id: e.key + 1,
            title: e.value.title,
            excerpt: e.value.excerpt,
            content: e.value.content,
            imagePath: e.value.imagePath,
            shoeId: e.value.shoeId,
            sortOrder: e.value.sortOrder,
          ),
        )
        .toList();
  }

  List<ShoeModel> getShoes({
    String keyword = '',
    String? category,
    bool featuredOnly = false,
  }) {
    _ensureSeeded();
    final q = keyword.trim().toLowerCase();
    return _shoes.where((s) {
      if (featuredOnly && !s.isFeatured) return false;
      if (category != null && category.isNotEmpty && category != 'All') {
        if (s.category != category) return false;
      }
      if (q.isNotEmpty) {
        final match = s.name.toLowerCase().contains(q) ||
            s.shortName.toLowerCase().contains(q) ||
            s.subtitle.toLowerCase().contains(q);
        if (!match) return false;
      }
      return true;
    }).toList();
  }

  ShoeModel? getShoeById(int id) {
    _ensureSeeded();
    for (final s in _shoes) {
      if (s.id == id) return s;
    }
    return null;
  }

  ShoeModel? getShoeBySlug(String slug) {
    _ensureSeeded();
    for (final s in _shoes) {
      if (s.slug == slug) return s;
    }
    return null;
  }

  List<StoryModel> getStories() {
    _ensureSeeded();
    final result = List<StoryModel>.from(_stories);
    result.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return result;
  }

  StoryModel? getStoryById(int id) {
    _ensureSeeded();
    for (final s in _stories) {
      if (s.id == id) return s;
    }
    return null;
  }

  List<CartItemModel> getCartItems() {
    _ensureSeeded();
    return List<CartItemModel>.from(_cart.reversed);
  }

  int getCartItemCount() {
    _ensureSeeded();
    return _cart.fold(0, (sum, item) => sum + item.quantity);
  }

  void addToCart({
    required int shoeId,
    String size = '41',
    int quantity = 1,
  }) {
    _ensureSeeded();
    final shoe = getShoeById(shoeId);
    if (shoe == null || quantity <= 0) return;

    final idx = _cart.indexWhere((i) => i.shoeId == shoeId && i.size == size);
    if (idx >= 0) {
      final old = _cart[idx];
      _cart[idx] = CartItemModel(
        id: old.id,
        shoeId: old.shoeId,
        size: old.size,
        quantity: old.quantity + quantity,
        addedAt: old.addedAt,
        shoeName: old.shoeName,
        shortName: old.shortName,
        category: old.category,
        unitPrice: old.unitPrice,
        imagePath: old.imagePath,
        accentColor: old.accentColor,
      );
    } else {
      _cart.add(
        CartItemModel(
          id: _nextCartId++,
          shoeId: shoeId,
          size: size,
          quantity: quantity,
          addedAt: DateTime.now(),
          shoeName: shoe.name,
          shortName: shoe.shortName,
          category: shoe.category,
          unitPrice: shoe.price,
          imagePath: shoe.imagePath,
          accentColor: shoe.accentColor,
        ),
      );
    }
  }

  void updateCartQuantity(int cartItemId, int newQty) {
    _ensureSeeded();
    final idx = _cart.indexWhere((i) => i.id == cartItemId);
    if (idx < 0) return;
    if (newQty <= 0) {
      _cart.removeAt(idx);
      return;
    }
    final old = _cart[idx];
    _cart[idx] = CartItemModel(
      id: old.id,
      shoeId: old.shoeId,
      size: old.size,
      quantity: newQty,
      addedAt: old.addedAt,
      shoeName: old.shoeName,
      shortName: old.shortName,
      category: old.category,
      unitPrice: old.unitPrice,
      imagePath: old.imagePath,
      accentColor: old.accentColor,
    );
  }

  void removeCartItem(int cartItemId) {
    _ensureSeeded();
    _cart.removeWhere((i) => i.id == cartItemId);
  }

  void clearCart() {
    _ensureSeeded();
    _cart.clear();
  }

  OrderModel checkout() {
    _ensureSeeded();
    if (_cart.isEmpty) {
      throw StateError('Giỏ hàng đang trống, không thể đặt hàng.');
    }

    final orderId = _nextOrderId++;
    final items = _cart
        .map(
          (i) => OrderItemModel(
            id: _nextOrderItemId++,
            orderId: orderId,
            shoeId: i.shoeId,
            shoeName: i.shoeName,
            size: i.size,
            unitPrice: i.unitPrice,
            quantity: i.quantity,
          ),
        )
        .toList();

    final order = OrderModel(
      id: orderId,
      totalAmount: _cart.fold(0, (sum, i) => sum + i.subtotal),
      itemCount: _cart.fold(0, (sum, i) => sum + i.quantity),
      status: 'CONFIRMED',
      createdAt: DateTime.now(),
      items: items,
    );

    _orders.insert(0, order);
    _cart.clear();
    return order;
  }

  List<OrderModel> getOrders() {
    _ensureSeeded();
    return List.unmodifiable(_orders);
  }
}
