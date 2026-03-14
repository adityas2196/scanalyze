import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class ReceiptService {
  late Interpreter _interpreter;

  /// Load TFLite model
  Future<void> loadModel() async {
    _interpreter = await Interpreter.fromAsset('assets/tflite_data/vendor_classifier.tflite');
  }


  /// Perform OCR using ML Kit
  Future<String> extractText(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final textRecognizer = TextRecognizer();
    final RecognizedText recognizedText =
    await textRecognizer.processImage(inputImage);

    return recognizedText.text;
  }

  /// Run your NLP model on the extracted text
  Future<String> categorizeText(String text) async {
    // Replace with your real tokenizer logic
    List<int> tokenizedInput = _simpleTokenizer(text);

    var input = [tokenizedInput];
    var output = List.filled(1 * 5, 0).reshape([1, 5]); // Example: 5 categories

    _interpreter.run(input, output);

    int categoryIndex = output[0].indexOf(output[0].reduce((a, b) => a > b ? a : b));

    return _mapCategory(categoryIndex);
  }

  /// Dummy tokenizer — replace with your trained tokenizer
  List<int> _simpleTokenizer(String text) {
    return text.split(" ").map((word) => word.length % 100).toList();
  }

  /// Map model output to category labels
  String _mapCategory(int index) {
    const categories = ["Groceries", "Transport", "Food", "Bills", "Other"];
    return categories[index];
  }
}
