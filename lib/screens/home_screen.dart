import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Receipts'),
      ),
      body: const Center(
        child: Text('No receipts yet.\nTap + to add one!', 
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18)),
      ),
      floatingActionButton: FloatingActionButton.large(
        onPressed: () {
          // TODO: Navigate to add receipt screen
          Navigator.pushNamed(context, '/add_receipt');
        },
        child: const Icon(Icons.add, size: 64),
        // Increase the size of the button
        // You can use FloatingActionButton.large for a bigger button
        // Requires Flutter 3.7 or newer
        // If not available, use the default with larger icon
        // shape and size can also be customized
        // For more customization:
        // shape: CircleBorder(),
        // backgroundColor: Colors.blue,
        // mini: false, // default is false
      ),
    );
  }
}