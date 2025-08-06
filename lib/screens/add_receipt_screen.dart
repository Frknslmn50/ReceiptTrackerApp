import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'dart:io';
import 'package:uuid/uuid.dart';
import '../models/receipt.dart';
import '../models/item.dart';
import '../services/database_service.dart';
import '../services/ocr_parser.dart'; // <-- Import the OCR parser

class AddReceiptScreen extends StatefulWidget {
  const AddReceiptScreen({Key? key}) : super(key: key);

  @override
  State<AddReceiptScreen> createState() => _AddReceiptScreenState();
}

class _AddReceiptScreenState extends State<AddReceiptScreen> {
  File? _image;
  String _ocrText = '';
  bool _isProcessing = false;

  // Controllers for manual entry or auto-fill from OCR
  final TextEditingController _vendorController = TextEditingController();
  final TextEditingController _totalController = TextEditingController();

  // Parsed data from OCR
  String _parsedVendor = '';
  String _parsedDate = '';
  String _parsedTime = '';
  double _parsedTotal = 0.0;
  List<Map<String, dynamic>> _parsedItems = [];

  Future<void> _captureImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _isProcessing = true;
        _ocrText = '';
      });
      await _runOCR(_image!);
    }
  }

  Future<void> _runOCR(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final textRecognizer = GoogleMlKit.vision.textRecognizer();
    try {
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
      setState(() {
        _ocrText = recognizedText.text;
        // Parse the OCR text and autofill fields
        final data = parseReceipt(_ocrText);
        _parsedVendor = data.vendor;
        _parsedDate = data.date;
        _parsedTime = data.time;
        _parsedTotal = data.total;
        _parsedItems = data.items;
        _vendorController.text = _parsedVendor;
        _totalController.text = _parsedTotal != 0.0 ? _parsedTotal.toStringAsFixed(2) : '';
      });
    } catch (e) {
      setState(() {
        _ocrText = 'Error running OCR: $e';
      });
    } finally {
      setState(() {
        _isProcessing = false;
      });
      textRecognizer.close();
    }
  }

  Future<void> _saveReceipt() async {
    final vendor = _vendorController.text.isNotEmpty ? _vendorController.text : _parsedVendor;
    final total = double.tryParse(_totalController.text) ?? _parsedTotal;

    final receiptId = const Uuid().v4();

    // Parse date
    DateTime date = DateTime.now();
    if (_parsedDate.isNotEmpty && _parsedTime.isNotEmpty) {
      // Convert dd.mm.yyyy to yyyy-mm-dd for DateTime.parse
      final parts = _parsedDate.split(RegExp(r'[./-]'));
      if (parts.length == 3) {
        final isoDate = '${parts[2]}-${parts[1].padLeft(2, '0')}-${parts[0].padLeft(2, '0')}T${_parsedTime.padLeft(5, '0')}';
        date = DateTime.tryParse(isoDate) ?? DateTime.now();
      }
    }

    final receipt = Receipt(
      id: receiptId,
      vendor: vendor,
      date: date,
      total: total,
      imagePath: _image?.path ?? '',
      rawText: _ocrText,
      items: _parsedItems.map((item) => Item(
        id: const Uuid().v4(),
        receiptId: receiptId,
        name: item['name'] ?? '',
        quantity: 1, // Default for now
        price: item['price']?.toDouble() ?? 0.0,
        type: '', // You can extend this later
      )).toList(),
    );

    await DatabaseService().saveReceipt(receipt);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Receipt saved!')));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Receipt')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _image != null
                  ? Image.file(_image!)
                  : const Text('No receipt image captured.'),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _isProcessing ? null : _captureImage,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Capture Receipt'),
              ),
              const SizedBox(height: 16),
              if (_isProcessing) const CircularProgressIndicator(),
              if (_ocrText.isNotEmpty && !_isProcessing)
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        Text(
                          _ocrText,
                          style: const TextStyle(fontSize: 16),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _vendorController,
                          decoration: const InputDecoration(labelText: 'Vendor (edit or fill)'),
                        ),
                        TextField(
                          controller: _totalController,
                          decoration: const InputDecoration(labelText: 'Total (edit or fill)'),
                          keyboardType: TextInputType.number,
                        ),
                        if (_parsedItems.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          const Text('Parsed Items:', style: TextStyle(fontWeight: FontWeight.bold)),
                          ..._parsedItems.map((item) => ListTile(
                            title: Text(item['name'] ?? ''),
                            trailing: Text('${item['price'] ?? ''} ₺'),
                          )),
                        ],
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _saveReceipt,
                          icon: const Icon(Icons.save),
                          label: const Text('Save Receipt'),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}