import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/receipt.dart';
import '../models/item.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'receipts.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE receipts (
            id TEXT PRIMARY KEY,
            vendor TEXT,
            date INTEGER,
            total REAL,
            imagePath TEXT,
            rawText TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE items (
            id TEXT PRIMARY KEY,
            receiptId TEXT,
            name TEXT,
            quantity INTEGER,
            price REAL,
            type TEXT,
            FOREIGN KEY (receiptId) REFERENCES receipts (id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  // Save a receipt and its items
  Future<void> saveReceipt(Receipt receipt) async {
    final db = await database;
    // Insert receipt
    await db.insert(
      'receipts',
      {
        'id': receipt.id,
        'vendor': receipt.vendor,
        'date': receipt.date.millisecondsSinceEpoch,
        'total': receipt.total,
        'imagePath': receipt.imagePath,
        'rawText': receipt.rawText,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    // Insert items
    for (var item in receipt.items) {
      await db.insert(
        'items',
        {
          'id': item.id,
          'receiptId': item.receiptId,
          'name': item.name,
          'quantity': item.quantity,
          'price': item.price,
          'type': item.type,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  // Get all receipts with their items
  Future<List<Receipt>> getReceipts() async {
    final db = await database;
    final receiptMaps = await db.query('receipts', orderBy: 'date DESC');
    List<Receipt> receipts = [];

    for (var receiptMap in receiptMaps) {
      final itemsMaps = await db.query(
        'items',
        where: 'receiptId = ?',
        whereArgs: [receiptMap['id']],
      );
      List<Item> items = itemsMaps.map((itemMap) {
        return Item(
          id: itemMap['id'] as String,
          receiptId: itemMap['receiptId'] as String,
          name: itemMap['name'] as String,
          quantity: itemMap['quantity'] as int,
          price: itemMap['price'] as double,
          type: itemMap['type'] as String?,
        );
      }).toList();

      receipts.add(Receipt(
        id: receiptMap['id'] as String,
        vendor: receiptMap['vendor'] as String,
        date: DateTime.fromMillisecondsSinceEpoch(receiptMap['date'] as int),
        total: receiptMap['total'] as double,
        imagePath: receiptMap['imagePath'] as String,
        rawText: receiptMap['rawText'] as String,
        items: items,
      ));
    }
    return receipts;
  }

  // Delete a receipt and its items
  Future<void> deleteReceipt(String receiptId) async {
    final db = await database;
    await db.delete('items', where: 'receiptId = ?', whereArgs: [receiptId]);
    await db.delete('receipts', where: 'id = ?', whereArgs: [receiptId]);
  }

  // (You can also add update methods as needed)
}