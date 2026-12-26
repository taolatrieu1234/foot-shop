import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/mon_gio_hang.dart';
import '../models/danh_muc.dart';
import '../models/don_hang.dart';
import '../models/giay.dart';
import '../models/meo_hay.dart';
import 'du_lieu_mau.dart';

/// Singleton quản lý SQLite `footshop.db` (hỗ trợ Android, iOS & Windows FFI).
///
/// Gồm 6 bảng:
/// `categories`, `shoes`, `stories`, `cart_items`, `orders`, `order_items`.
class FootshopDbHelper {
  FootshopDbHelper._();
  static final FootshopDbHelper instance = FootshopDbHelper._();

  static const _dbName = 'footshop.db';
  static const _dbVersion = 8;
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
    if (oldVersion < 6) {
      await db.execute(
        "ALTER TABLE orders ADD COLUMN customer_name TEXT NOT NULL DEFAULT ''",
      );
      await db.execute(
        "ALTER TABLE orders ADD COLUMN customer_phone TEXT NOT NULL DEFAULT ''",
      );
      await db.execute(
        "ALTER TABLE orders ADD COLUMN shipping_address TEXT NOT NULL DEFAULT ''",
      );
      await db.execute(
        "ALTER TABLE orders ADD COLUMN note TEXT NOT NULL DEFAULT ''",
      );
      await db.execute(
        "ALTER TABLE orders ADD COLUMN payment_method TEXT NOT NULL DEFAULT 'BANK_TRANSFER'",
      );
    }
    if (oldVersion < 7) {
      for (final shoe in FootshopSeedData.shoes) {
        await db.update(
          'shoes',
          {'tagline': shoe.tagline, 'subtitle': shoe.subtitle},
          where: 'slug = ?',
          whereArgs: [shoe.slug],
        );
      }
      final shoeRows = await db.query('shoes', columns: ['id', 'slug']);
      final idBySlug = {
        for (final row in shoeRows) row['slug'] as String: row['id'] as int,
      };
      await db.delete('stories');
      for (final story in FootshopSeedData.stories(idBySlug)) {
        await db.insert('stories', story.toMap());
      }
    }
    if (oldVersion < 8) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS categories (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          code TEXT UNIQUE NOT NULL,
          name TEXT NOT NULL,
          sort_order INTEGER NOT NULL DEFAULT 0
        )
      ''');
      for (final cat in FootshopSeedData.categories) {
        await db.insert(
          'categories',
          cat.toMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        code TEXT UNIQUE NOT NULL,
        name TEXT NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0
      )
    ''');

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
        customer_name TEXT NOT NULL DEFAULT '',
        customer_phone TEXT NOT NULL DEFAULT '',
        shipping_address TEXT NOT NULL DEFAULT '',
        note TEXT NOT NULL DEFAULT '',
        payment_method TEXT NOT NULL DEFAULT 'BANK_TRANSFER',
        status TEXT NOT NULL DEFAULT 'AWAITING_VERIFICATION',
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
    for (final cat in FootshopSeedData.categories) {
      await db.insert(
        'categories',
        cat.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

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

  /// Thêm mẫu giày mới từ trang Admin.
  Future<int> insertShoe(ShoeModel shoe) async {
    final slug = shoe.slug.trim().toLowerCase();
    if (slug.isEmpty) {
      throw StateError('Mã đường dẫn (slug) không được để trống.');
    }
    if (kIsWeb) return _webStore.insertShoe(shoe.copyWith(slug: slug));
    final db = await database;
    final dup = await db.query(
      'shoes',
      columns: ['id'],
      where: 'slug = ?',
      whereArgs: [slug],
      limit: 1,
    );
    if (dup.isNotEmpty) {
      throw StateError('Slug "$slug" đã tồn tại.');
    }
    return db.insert('shoes', shoe.copyWith(slug: slug).toMap()..remove('id'));
  }

  /// Cập nhật thông tin mẫu giày hiện có.
  Future<void> updateShoe(ShoeModel shoe) async {
    final id = shoe.id;
    if (id == null) {
      throw StateError('Không tìm thấy ID giày cần sửa.');
    }
    final slug = shoe.slug.trim().toLowerCase();
    if (kIsWeb) {
      _webStore.updateShoe(shoe.copyWith(slug: slug));
      return;
    }
    final db = await database;
    final dup = await db.query(
      'shoes',
      columns: ['id'],
      where: 'slug = ? AND id != ?',
      whereArgs: [slug, id],
      limit: 1,
    );
    if (dup.isNotEmpty) {
      throw StateError('Slug "$slug" đã được dùng cho mẫu giày khác.');
    }
    await db.update(
      'shoes',
      shoe.copyWith(slug: slug).toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Xóa mẫu giày theo ID (FK tự xóa giỏ liên quan và đặt `stories.shoe_id = NULL`).
  Future<void> deleteShoe(int id) async {
    if (kIsWeb) {
      _webStore.deleteShoe(id);
      return;
    }
    await (await database).delete(
      'shoes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // =========================================================================
  // 1B. BẢNG `categories` (quản lý danh mục giày)
  // =========================================================================

  Future<List<CategoryModel>> getCategories() async {
    if (kIsWeb) return _webStore.getCategories();
    final rows = await (await database).query(
      'categories',
      orderBy: 'sort_order ASC, id ASC',
    );
    return rows.map(CategoryModel.fromMap).toList();
  }

  Future<int> countShoesInCategory(String code) async {
    if (kIsWeb) return _webStore.countShoesInCategory(code);
    final res = await (await database).rawQuery(
      'SELECT COUNT(*) AS total FROM shoes WHERE category = ?',
      [code],
    );
    return (res.first['total'] as int?) ?? 0;
  }

  Future<int> insertCategory(CategoryModel category) async {
    final code = category.code.trim();
    final name = category.name.trim();
    if (code.isEmpty || name.isEmpty) {
      throw StateError('Mã và tên danh mục không được để trống.');
    }
    if (kIsWeb) {
      return _webStore.insertCategory(
        category.copyWith(code: code, name: name),
      );
    }
    final db = await database;
    final dup = await db.query(
      'categories',
      columns: ['id'],
      where: 'LOWER(code) = ?',
      whereArgs: [code.toLowerCase()],
      limit: 1,
    );
    if (dup.isNotEmpty) {
      throw StateError('Mã danh mục "$code" đã tồn tại.');
    }
    return db.insert(
      'categories',
      category.copyWith(code: code, name: name).toMap()..remove('id'),
    );
  }

  Future<void> updateCategory(CategoryModel category) async {
    final id = category.id;
    final name = category.name.trim();
    if (id == null) {
      throw StateError('Không tìm thấy ID danh mục cần sửa.');
    }
    if (name.isEmpty) {
      throw StateError('Tên danh mục không được để trống.');
    }
    if (kIsWeb) {
      _webStore.updateCategory(category.copyWith(name: name));
      return;
    }
    await (await database).update(
      'categories',
      {'name': name, 'sort_order': category.sortOrder},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteCategory(int id) async {
    if (kIsWeb) {
      _webStore.deleteCategory(id);
      return;
    }
    final db = await database;
    final rows = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return;
    final cat = CategoryModel.fromMap(rows.first);
    final count = await countShoesInCategory(cat.code);
    if (count > 0) {
      throw StateError(
        'Không thể xóa vì còn $count đôi giày thuộc danh mục "${cat.name}".',
      );
    }
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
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
  Future<OrderModel> checkout({
    required String customerName,
    required String customerPhone,
    required String shippingAddress,
    String note = '',
  }) async {
    final name = customerName.trim();
    final phone = customerPhone.trim();
    final address = shippingAddress.trim();
    final cleanNote = note.trim();

    if (kIsWeb) {
      return _webStore.checkout(
        customerName: name,
        customerPhone: phone,
        shippingAddress: address,
        note: cleanNote,
      );
    }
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
        'customer_name': name,
        'customer_phone': phone,
        'shipping_address': address,
        'note': cleanNote,
        'payment_method': 'BANK_TRANSFER',
        'status': OrderStatus.awaitingVerification,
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
        customerName: name,
        customerPhone: phone,
        shippingAddress: address,
        note: cleanNote,
        paymentMethod: 'BANK_TRANSFER',
        status: OrderStatus.awaitingVerification,
        createdAt: createdAt,
        items: persistedItems,
      );
    });
  }

  Future<void> updateOrderStatus(int orderId, String status) async {
    if (kIsWeb) {
      _webStore.updateOrderStatus(orderId, status);
      return;
    }
    await (await database).update(
      'orders',
      {'status': status},
      where: 'id = ?',
      whereArgs: [orderId],
    );
  }

  /// Tra cứu 1 đơn hàng cho khách vãng lai (bắt buộc khớp CẢ mã đơn VÀ SĐT).
  Future<OrderModel?> lookupOrder({
    required int orderId,
    required String customerPhone,
  }) async {
    final normalizedPhone = customerPhone.replaceAll(RegExp(r'\D'), '');
    if (normalizedPhone.isEmpty) return null;
    if (kIsWeb) {
      return _webStore.lookupOrder(
        orderId: orderId,
        customerPhone: normalizedPhone,
      );
    }
    final db = await database;
    final rows = await db.query(
      'orders',
      where:
          "id = ? AND REPLACE(REPLACE(REPLACE(customer_phone, ' ', ''), '-', ''), '.', '') = ?",
      whereArgs: [orderId, normalizedPhone],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final itemRows = await db.query(
      'order_items',
      where: 'order_id = ?',
      whereArgs: [orderId],
      orderBy: 'id ASC',
    );
    return OrderModel.fromMap(
      rows.first,
      items: itemRows.map(OrderItemModel.fromMap).toList(),
    );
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
class FootshopWebStore {
  bool _initialized = false;
  late List<CategoryModel> _categories;
  late List<ShoeModel> _shoes;
  late List<StoryModel> _stories;
  final List<CartItemModel> _cart = [];
  final List<OrderModel> _orders = [];
  int _nextCategoryId = 1;
  int _nextShoeId = 1;
  int _nextCartId = 1;
  int _nextOrderId = 1;
  int _nextOrderItemId = 1;

  void _ensureSeeded() {
    if (_initialized) return;
    _initialized = true;

    _categories = FootshopSeedData.categories
        .map((c) => c.copyWith(id: _nextCategoryId++))
        .toList();

    _shoes = FootshopSeedData.shoes
        .map((s) => s.copyWith(id: _nextShoeId++))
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

  int insertShoe(ShoeModel shoe) {
    _ensureSeeded();
    final slug = shoe.slug.trim().toLowerCase();
    if (_shoes.any((s) => s.slug == slug)) {
      throw StateError('Slug "$slug" đã tồn tại.');
    }
    final id = _nextShoeId++;
    _shoes.add(shoe.copyWith(id: id, slug: slug));
    return id;
  }

  void updateShoe(ShoeModel shoe) {
    _ensureSeeded();
    final id = shoe.id;
    final idx = _shoes.indexWhere((s) => s.id == id);
    if (idx < 0) return;
    final slug = shoe.slug.trim().toLowerCase();
    if (_shoes.any((s) => s.slug == slug && s.id != id)) {
      throw StateError('Slug "$slug" đã được dùng cho mẫu giày khác.');
    }
    _shoes[idx] = shoe.copyWith(slug: slug);
  }

  void deleteShoe(int id) {
    _ensureSeeded();
    _shoes.removeWhere((s) => s.id == id);
    _cart.removeWhere((c) => c.shoeId == id);
    for (var i = 0; i < _stories.length; i++) {
      final st = _stories[i];
      if (st.shoeId == id) {
        _stories[i] = StoryModel(
          id: st.id,
          title: st.title,
          excerpt: st.excerpt,
          content: st.content,
          imagePath: st.imagePath,
          shoeId: null,
          sortOrder: st.sortOrder,
        );
      }
    }
  }

  List<CategoryModel> getCategories() {
    _ensureSeeded();
    final result = List<CategoryModel>.from(_categories);
    result.sort((a, b) {
      final cmp = a.sortOrder.compareTo(b.sortOrder);
      return cmp != 0 ? cmp : (a.id ?? 0).compareTo(b.id ?? 0);
    });
    return result;
  }

  int countShoesInCategory(String code) {
    _ensureSeeded();
    return _shoes.where((s) => s.category == code).length;
  }

  int insertCategory(CategoryModel category) {
    _ensureSeeded();
    final code = category.code.trim();
    if (_categories.any((c) => c.code.toLowerCase() == code.toLowerCase())) {
      throw StateError('Mã danh mục "$code" đã tồn tại.');
    }
    final id = _nextCategoryId++;
    _categories.add(category.copyWith(id: id, code: code));
    return id;
  }

  void updateCategory(CategoryModel category) {
    _ensureSeeded();
    final idx = _categories.indexWhere((c) => c.id == category.id);
    if (idx < 0) return;
    _categories[idx] = _categories[idx].copyWith(
      name: category.name.trim(),
      sortOrder: category.sortOrder,
    );
  }

  void deleteCategory(int id) {
    _ensureSeeded();
    final idx = _categories.indexWhere((c) => c.id == id);
    if (idx < 0) return;
    final cat = _categories[idx];
    final count = countShoesInCategory(cat.code);
    if (count > 0) {
      throw StateError(
        'Không thể xóa vì còn $count đôi giày thuộc danh mục "${cat.name}".',
      );
    }
    _categories.removeAt(idx);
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

  OrderModel checkout({
    required String customerName,
    required String customerPhone,
    required String shippingAddress,
    String note = '',
  }) {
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
      customerName: customerName.trim(),
      customerPhone: customerPhone.trim(),
      shippingAddress: shippingAddress.trim(),
      note: note.trim(),
      paymentMethod: 'BANK_TRANSFER',
      status: OrderStatus.awaitingVerification,
      createdAt: DateTime.now(),
      items: items,
    );

    _orders.insert(0, order);
    _cart.clear();
    return order;
  }

  void updateOrderStatus(int orderId, String status) {
    _ensureSeeded();
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx < 0) return;
    final old = _orders[idx];
    _orders[idx] = OrderModel(
      id: old.id,
      totalAmount: old.totalAmount,
      itemCount: old.itemCount,
      customerName: old.customerName,
      customerPhone: old.customerPhone,
      shippingAddress: old.shippingAddress,
      note: old.note,
      paymentMethod: old.paymentMethod,
      status: status,
      createdAt: old.createdAt,
      items: old.items,
    );
  }

  OrderModel? lookupOrder({
    required int orderId,
    required String customerPhone,
  }) {
    _ensureSeeded();
    final normalizedPhone = customerPhone.replaceAll(RegExp(r'\D'), '');
    for (final order in _orders) {
      final orderPhone = order.customerPhone.replaceAll(RegExp(r'\D'), '');
      if (order.id == orderId && orderPhone == normalizedPhone) {
        return order;
      }
    }
    return null;
  }

  List<OrderModel> getOrders() {
    _ensureSeeded();
    return List.unmodifiable(_orders);
  }
}
