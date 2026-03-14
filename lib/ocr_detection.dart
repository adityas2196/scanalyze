import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';


class OCRDetection{

  Future<void> performOCR(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

    final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
    final String rawText = recognizedText.text;

    print("Extracted Text: $rawText");

    await processTextWithNLP(rawText); // call NLP
  }

  Future<void> processTextWithNLP(String text) async {
    final lines = text.split('\n');

    String? vendor;
    String? total;
    String? date;
    List<String> items = [];

    final totalRegex = RegExp(r'(total|amount|subtotal)[^\d]*([\d.,]+)', caseSensitive: false);
    final dateRegex = RegExp(r'\b(\d{1,2}[/-]\d{1,2}[/-]\d{2,4})\b');
    final vendorRegex = RegExp(r'^[A-Za-z\s&]+$');

    for (String line in lines) {
      if (vendor == null && vendorRegex.hasMatch(line.trim())) {
        vendor = line.trim();
      }

      if (total == null && totalRegex.hasMatch(line)) {
        total = totalRegex.firstMatch(line)?.group(2);
      }

      if (date == null && dateRegex.hasMatch(line)) {
        date = dateRegex.firstMatch(line)?.group(0);
      }

      if (line.contains(RegExp(r'[A-Za-z]+\s+\d+'))) {
        items.add(line.trim());
      }
    }

    print("Vendor: $vendor");
    print("Date: $date");
    print("Total: $total");
    print("Items: $items");

    // Optional: Categorize based on keywords
    final category = categorizeReceipt(items);
    print("Category: $category");
  }

  String categorizeReceipt(List<String> items) {
    final categories = {
      "groceries": ["milk", "bread", "rice", "vegetables"],
      "electronics": ["charger", "phone", "cable", "tv"],
      "restaurant": ["pizza", "burger", "coffee", "tea"],
      "transport": ["uber", "taxi", "train", "bus"]
    };

    for (var item in items) {
      for (var entry in categories.entries) {
        for (var keyword in entry.value) {
          if (item.toLowerCase().contains(keyword)) {
            return entry.key;
          }
        }
      }
    }
    return "uncategorized";
  }


  Future<void> saveReceiptData({
    required String vendor,
    required String date,
    required String total,
    required List<String> items,
    required String category,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      print("User not signed in.");
      return;
    }

    final receipt = {
      'vendor': vendor,
      'date': date,
      'total': total,
      'items': items,
      'category': category,
      'timestamp': FieldValue.serverTimestamp(),
    };

    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('receipts')
        .add(receipt);

    print("Receipt saved to Firestore");
  }

  Stream<QuerySnapshot> getReceipts() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('receipts')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }



}