import 'package:flutter/material.dart';
import 'receipt_list_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Receipt Tracker Home')),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ReceiptListScreen()),
            );
          },
          child: const Text('View Receipts'),
        ),
      ),
    );
  }
}