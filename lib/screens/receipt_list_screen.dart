import 'package:flutter/material.dart';
import '../models/receipt.dart';
import '../services/database_service.dart';
import 'add_receipt_screen.dart';
import 'receipt_details_screen.dart';

class ReceiptListScreen extends StatefulWidget {
  const ReceiptListScreen({Key? key}) : super(key: key);

  @override
  State<ReceiptListScreen> createState() => _ReceiptListScreenState();
}

class _ReceiptListScreenState extends State<ReceiptListScreen> {
  late Future<List<Receipt>> _receiptsFuture;

  @override
  void initState() {
    super.initState();
    _loadReceipts();
  }

  void _loadReceipts() {
    _receiptsFuture = DatabaseService().getReceipts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Receipts')),
      body: FutureBuilder<List<Receipt>>(
        future: _receiptsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No receipts yet.'));
          }
          final receipts = snapshot.data!;
          return ListView.builder(
            itemCount: receipts.length,
            itemBuilder: (context, index) {
              final receipt = receipts[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                child: ListTile(
                  title: Text(receipt.vendor),
                  subtitle: Text('${receipt.date.year}-${receipt.date.month}-${receipt.date.day}'),
                  trailing: Text('\$${receipt.total.toStringAsFixed(2)}'),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ReceiptDetailScreen(receipt: receipt),
                      ),
                    );
                    setState(_loadReceipts); // Refresh in case of delete
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddReceiptScreen()),
          );
          setState(_loadReceipts); // Refresh after adding
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}