import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../models/portrait_model.dart';
import '../models/shoe_model.dart';
import '../models/shoe_part_model.dart';
import '../models/story_model.dart';
import 'footshop_seed_data.dart';

/// Singleton quản lý SQLite `footshop.db` (hỗ trợ Android, iOS & Windows FFI).
///
/// Gồm 8 bảng (tương ứng 7 mục thiết kế trong `hệ thống.md`):
/// `shoes`, `shoe_parts`, `bird_portraits`, `stories`,
/// `cart_items`, `orders`, `order_items`, `newsletter_subscribers`.
class FootshopDbHelper {
  FootshopDbHelper._();
  static final FootshopDbHelper instance = FootshopDbHelper._();

  static const _dbName = 'footshop.db';
  static const _dbVersion = 1;
  static bool _ffiInitialized = false;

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
    );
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
      CREATE TABLE shoe_parts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        shoe_id INTEGER NOT NULL,
        part_key TEXT NOT NULL,
        part_label TEXT NOT NULL,
        description TEXT NOT NULL,
        layer_order INTEGER NOT NULL,
        image_path TEXT NOT NULL,
        FOREIGN KEY (shoe_id) REFERENCES shoes (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE bird_portraits (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        shoe_id INTEGER NOT NULL,
        bird_name TEXT NOT NULL,
        summary TEXT NOT NULL,
        story TEXT NOT NULL,
        bird_image_path TEXT NOT NULL,
        frame_color TEXT NOT NULL,
        FOREIGN KEY (shoe_id) REFERENCES shoes (id) ON DELETE CASCADE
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

    await db.execute('''
      CREATE TABLE newsletter_subscribers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT UNIQUE NOT NULL,
        subscribed_at TEXT NOT NULL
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

    final cardinalId = shoeIdBySlug['cardinal'];
    if (cardinalId != null) {
      for (final part in FootshopSeedData.cardinalParts(cardinalId)) {
        await db.insert('shoe_parts', part.toMap());
      }
    }

    for (final portrait in FootshopSeedData.portraits(shoeIdBySlug)) {
      await db.insert('bird_portraits', portrait.toMap());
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
    final rows = await (await database).query(
      'shoes',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : ShoeModel.fromMap(rows.first);
  }

  Future<ShoeModel?> getShoeBySlug(String slug) async {
    final rows = await (await database).query(
      'shoes',
      where: 'slug = ?',
      whereArgs: [slug],
      limit: 1,
    );
    return rows.isEmpty ? null : ShoeModel.fromMap(rows.first);
  }

  // =========================================================================
  // 2. BẢNG `shoe_parts` (trang `LOOK`)
  // =========================================================================

  Future<List<ShoePartModel>> getShoeParts(int shoeId) async {
    final rows = await (await database).query(
      'shoe_parts',
      where: 'shoe_id = ?',
      whereArgs: [shoeId],
      orderBy: 'layer_order ASC',
    );
    return rows.map(ShoePartModel.fromMap).toList();
  }

  // =========================================================================
  // 3. BẢNG `bird_portraits` (trang `PORTRAITS`)
  // =========================================================================

  Future<List<PortraitModel>> getPortraits() async {
    final rows = await (await database).rawQuery('''
      SELECT p.id, p.shoe_id, p.bird_name, p.summary, p.story,
             p.bird_image_path, p.frame_color,
             s.name AS shoe_name, s.slug AS shoe_slug, s.image_path AS shoe_image_path
      FROM bird_portraits p
      INNER JOIN shoes s ON p.shoe_id = s.id
      ORDER BY p.id ASC
    ''');
    return rows.map(PortraitModel.fromJoinMap).toList();
  }

  Future<PortraitModel?> getPortraitById(int id) async {
    final rows = await (await database).rawQuery('''
      SELECT p.id, p.shoe_id, p.bird_name, p.summary, p.story,
             p.bird_image_path, p.frame_color,
             s.name AS shoe_name, s.slug AS shoe_slug, s.image_path AS shoe_image_path
      FROM bird_portraits p
      INNER JOIN shoes s ON p.shoe_id = s.id
      WHERE p.id = ?
      LIMIT 1
    ''', [id]);
    return rows.isEmpty ? null : PortraitModel.fromJoinMap(rows.first);
  }

  // =========================================================================
  // 4. BẢNG `stories` (trang `STORIES`)
  // =========================================================================

  Future<List<StoryModel>> getStories() async {
    final rows = await (await database).query(
      'stories',
      orderBy: 'sort_order ASC, id ASC',
    );
    return rows.map(StoryModel.fromMap).toList();
  }

  Future<StoryModel?> getStoryById(int id) async {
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

  Future<void> removeCartItem(int cartItemId) async => (await database).delete(
        'cart_items',
        where: 'id = ?',
        whereArgs: [cartItemId],
      );

  Future<void> clearCart() async => (await database).delete('cart_items');

  // =========================================================================
  // 6. BẢNG `orders` & `order_items` (`CHECK OUT` bằng Transaction)
  // =========================================================================

  /// Thực hiện đặt hàng trong 1 giao dịch nguyên tử:
  /// (1) tạo `orders` -> (2) chép sang `order_items` -> (3) xóa sạch `cart_items`.
  Future<OrderModel> checkout() async {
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

  // =========================================================================
  // 7. BẢNG `newsletter_subscribers` (trang `ROOST`)
  // =========================================================================

  /// Lưu email nhận tin; trả về `true` nếu thêm mới, `false` nếu đã tồn tại.
  Future<bool> subscribeNewsletter(String rawEmail) async {
    final email = rawEmail.trim().toLowerCase();
    final db = await database;
    return db.transaction((txn) async {
      final existing = await txn.query(
        'newsletter_subscribers',
        columns: ['id'],
        where: 'email = ?',
        whereArgs: [email],
        limit: 1,
      );
      if (existing.isNotEmpty) return false;

      await txn.insert('newsletter_subscribers', {
        'email': email,
        'subscribed_at': DateTime.now().toIso8601String(),
      });
      return true;
    });
  }

  Future<bool> isEmailSubscribed(String rawEmail) async {
    final email = rawEmail.trim().toLowerCase();
    final rows = await (await database).query(
      'newsletter_subscribers',
      columns: ['id'],
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<int> getSubscriberCount() async {
    final res = await (await database).rawQuery(
      'SELECT COUNT(*) AS total FROM newsletter_subscribers',
    );
    return (res.first['total'] as int?) ?? 0;
  }
}
