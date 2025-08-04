// This will be implemented with Hive, Sqflite, or another local DB

import '../models/receipt.dart';

class DatabaseService {
  Future<void> saveReceipt(Receipt receipt) async {
    // TODO: Store receipt locally
  }

  Future<List<Receipt>> getReceipts() async {
    // TODO: Retrieve receipts from local storage
    return [];
  }
}