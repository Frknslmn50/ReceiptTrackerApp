import 'package:flutter/material.dart';
import '../models/receipt.dart';
import '../models/item.dart';

class ReceiptDetailScreen extends StatelessWidget {
  final Receipt receipt;

  const ReceiptDetailScreen({Key? key, required this.receipt}) : super(key: key);

  String formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Receipt Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              receipt.vendor,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 8),
            Text('Date: ${formatDate(receipt.date)}'),
            SizedBox(height: 8),
            Text('Total: \$${receipt.total.toStringAsFixed(2)}',
                style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            Text(
              'Items',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: receipt.items.length,
                itemBuilder: (context, index) {
                  final item = receipt.items[index];
                  return ListTile(
                    title: Text(item.name),
                    subtitle: Text('Quantity: ${item.quantity}'),
                    trailing: Text('\$${item.price.toStringAsFixed(2)}'),
                  );
                },
              ),
            ),
            if (receipt.imagePath.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16.0),
                child: Image.asset(receipt.imagePath),
              ),
            SizedBox(height: 8),
            Text('Raw Text:', style: Theme.of(context).textTheme.titleSmall),
            Text(receipt.rawText),
          ],
        ),
      ),
    );
  }
}