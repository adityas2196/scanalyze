import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:scanalyze/model/receipt_model.dart';
import 'package:scanalyze/tflite_operations.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';

class ReceiptProvider extends ChangeNotifier {
  bool isLoading = false;
  String? extractedText;

  final ReceiptService _service = ReceiptService();
  String category = "";

  List<ReceiptModel> receipts = [];

  addReceipts(ReceiptModel receipt){
    receipts.add(receipt);
    notifyListeners();
  }

  Future<void> scanAndSaveReceipt(File imageFile) async {
    isLoading = true;
    notifyListeners();

    try {
      // OCR
      final inputImage = InputImage.fromFile(imageFile);
      final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
      extractedText = recognizedText.text;

      // NLP Parsing
      final vendor = _extractVendor(extractedText!);
      final date = _extractDate(extractedText!);
      final total = _extractTotalAmount(extractedText!);
      final categories = _extractCategories(extractedText!);

      // Upload image to Storage
      final uid = FirebaseAuth.instance.currentUser?.uid ?? "guest";
      final imageId = const Uuid().v4();
      final imageRef = FirebaseStorage.instance.ref().child('users/$uid/receipts/images/$imageId.jpg');
      await imageRef.putFile(imageFile);
      final imageUrl = await imageRef.getDownloadURL();

      // Generate PDF
      final pdfFile = await _createPdfFromImage(imageFile, extractedText!);
      final pdfRef = FirebaseStorage.instance.ref().child('users/$uid/receipts/pdf/$imageId.pdf');
      await pdfRef.putFile(pdfFile);
      final pdfUrl = await pdfRef.getDownloadURL();

      // Save to Firestore
      final receipt = ReceiptModel(
        id: imageId,
        vendor: vendor,
        date: date,
        totalAmount: total,
        categories: categories,
        imageUrl: imageUrl,
        pdfUrl: pdfUrl,
      );

      addReceipts(receipt);

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('receipts')
          .doc(imageId)
          .set(receipt.toMap());


      print('Receipt saved successfully!');
    } catch (e) {
      print('Error saving receipt: $e');
    }

    isLoading = false;
    notifyListeners();
  }

  //Fetch receipts
  Stream<List<ReceiptModel>> getReceipts() {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? "guest";
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('receipts')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => ReceiptModel.fromMap(doc.data())).toList());
  }

  //PDF creation
  Future<File> _createPdfFromImage(File imageFile, String extractedText) async {
    final pdf = pw.Document();
    final image = pw.MemoryImage(imageFile.readAsBytesSync());
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('Receipt Data', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Text(extractedText),
            pw.SizedBox(height: 20),
            pw.Image(image),
          ],
        ),
      ),
    );
    final outputDir = await getTemporaryDirectory();
    final pdfFile = File('${outputDir.path}/${const Uuid().v4()}.pdf');
    await pdfFile.writeAsBytes(await pdf.save());
    return pdfFile;
  }

  // NLP Helpers
  String _extractVendor(String text) {
    final lines = text.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    return lines.isNotEmpty ? lines.first : 'Unknown Vendor';
  }

  DateTime _extractDate(String text) {
    final dateRegex = RegExp(r'\b\d{1,2}[/-]\d{1,2}[/-]\d{2,4}\b');
    final match = dateRegex.firstMatch(text);
    if (match != null) {
      try {
        return DateFormat('dd/MM/yyyy').parse(match.group(0)!);
      } catch (_) {}
    }
    return DateTime.now();
  }

  double _extractTotalAmount(String text) {
    final totalRegex = RegExp(r'(total|amount)[^\d]*(\d+\.\d{2})', caseSensitive: false);
    final match = totalRegex.firstMatch(text);
    return match != null ? double.tryParse(match.group(2)!) ?? 0.0 : 0.0;
  }

  Map<String, double> _extractCategories(String text) {
    final Map<String, double> categories = {};
    final priceRegex = RegExp(r'£?(\d+\.\d{2})');
    final lines = text.split('\n');

    for (var line in lines) {
      final priceMatch = priceRegex.firstMatch(line);
      if (priceMatch != null) {
        final price = double.tryParse(priceMatch.group(1)!) ?? 0.0;
        if (line.toLowerCase().contains('bag')) {
          categories['Accessories'] = (categories['Accessories'] ?? 0) + price;
        } else if (line.toLowerCase().contains('shirt')) {
          categories['Clothing'] = (categories['Clothing'] ?? 0) + price;
        } else {
          categories['Others'] = (categories['Others'] ?? 0) + price;
        }
      }
    }
    return categories.isNotEmpty ? categories : {'Uncategorized': 0.0};
  }

  Future<String> savePdfLocally(Uint8List pdfBytes, {String fileName = "receipt"}) async {
    final directory = await getApplicationDocumentsDirectory();
    final filePath = "${directory.path}/$fileName.pdf";
    print('Pdf filepath is: $filePath');
    final file = File(filePath);
    await file.writeAsBytes(pdfBytes);
    return filePath;
  }

  Future<void> downloadPdfFromUrlAndShare(String pdfUrl, {String fileName = "receipt"}) async {
    try {
      // Step 1: Download PDF as bytes
      final response = await http.get(Uri.parse(pdfUrl));
      if (response.statusCode != 200) {
        throw Exception("Failed to download PDF: ${response.statusCode}");
      }

      final pdfBytes = response.bodyBytes; // Uint8List

      // Step 2: Save PDF locally
      final path = await savePdfLocally(pdfBytes, fileName: fileName);

      // Step 3: Share PDF
      await sharePdfFile(path);
    } catch (e) {
      throw Exception("Error downloading or sharing PDF: $e");
    }
  }

  Future<void> sharePdfFile(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      print('Pdf filepath is: $filePath');
      await SharePlus.instance.share(ShareParams(files: [XFile(filePath)], text: "Here’s your receipt PDF"));
    } else {
      throw Exception("PDF file not found at $filePath");
    }
  }

  void sortReceipts(int sortIndex) {
    switch (sortIndex) {
      case 0: // By modified date (newest first)
        receipts.sort((a, b) => b.date.compareTo(a.date));
        break;

      case 1: // By modified time (latest first, ignoring date)
        receipts.sort((a, b) {
          final timeA = TimeOfDay.fromDateTime(a.date);
          final timeB = TimeOfDay.fromDateTime(b.date);
          return (timeB.hour * 60 + timeB.minute)
              .compareTo(timeA.hour * 60 + timeA.minute);
        });
        break;

      case 2: // By name A-Z
        receipts.sort(
                (a, b) => a.vendor.toLowerCase().compareTo(b.vendor.toLowerCase()));
        break;

      case 3: // By name Z-A
        receipts.sort(
                (a, b) => b.vendor.toLowerCase().compareTo(a.vendor.toLowerCase()));
        break;
    }
    notifyListeners();
  }

  Future<void> processReceipt(File? image) async {
    await _service.loadModel();

    extractedText = await _service.extractText(image!);

    print('category: $extractedText');

    category = await _service.categorizeText(extractedText!);

    notifyListeners();
  }
}

