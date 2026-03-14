import 'dart:io';
import 'package:flutter/services.dart' show rootBundle; // For loading assets like fonts/images
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:permission_handler/permission_handler.dart'; // Use 'pw' prefix to avoid conflicts
class PdfApi {
  static Future<File> generateReceiptPdf({
    required String storeName,
    required DateTime date,
    required List<Map<String, dynamic>> items, // e.g., [{'name': 'Milk', 'quantity': 1, 'price': 2.99}]
    required double totalAmount,
    String? transactionId,
  }) async {
    final pdf = pw.Document();

    // (Optional) Load a custom font if you have one
    // final fontData = await rootBundle.load("assets/fonts/YourCustomFont.ttf");
    // final ttf = pw.Font.ttf(fontData);

    pdf.addPage(
      pw.MultiPage(
        // pageTheme: pw.PageTheme(
        //   font: ttf, // Use custom font
        //   pageFormat: PdfPageFormat.a4,
        //   margin: pw.EdgeInsets.all(32),
        // ),
        build: (pw.Context context) => [
          pw.Header(
            level: 0,
            child: pw.Text('Receipt - $storeName', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
          ),
          pw.Paragraph(text: 'Date: ${date.toLocal().toString().split(' ')[0]}'),
          if (transactionId != null) pw.Paragraph(text: 'Transaction ID: $transactionId'),
          pw.SizedBox(height: 20),

          // Items Table
          pw.TableHelper.fromTextArray(
            headers: ['Item', 'Quantity', 'Price', 'Total'],
            data: items.map((item) {
              num itemTotal = (item['quantity'] as num) * (item['price'] as num);
              return [
                item['name'],
                item['quantity'].toString(),
                (item['price'] as num).toStringAsFixed(2),
                itemTotal.toStringAsFixed(2),
              ];
            }).toList(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellAlignment: pw.Alignment.centerLeft,
            cellStyle: const pw.TextStyle(fontSize: 10),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
            border: pw.TableBorder.all(color: PdfColors.grey600, width: 0.5),
          ),
          pw.SizedBox(height: 20),

          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              'Total Amount: \$${totalAmount.toStringAsFixed(2)}',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 30),
          pw.Paragraph(
              text: 'Thank you for your business!',
              style: pw.TextStyle(fontStyle: pw.FontStyle.italic, color: PdfColors.grey600)
          ),
        ],
        footer: (pw.Context context) {
          return pw.Container(
            alignment: pw.Alignment.centerRight,
            margin: const pw.EdgeInsets.only(top: 1.0 * PdfPageFormat.cm),
            child: pw.Text(
              'Page ${context.pageNumber} of ${context.pagesCount}',
              style: pw.Theme.of(context).defaultTextStyle.copyWith(color: PdfColors.grey),
            ),
          );
        },
      ),
    );

    return saveDocument(name: 'receipt_${DateTime.now().millisecondsSinceEpoch}.pdf', pdf: pdf);
  }

  static Future<File> saveDocument({
    required String name,
    required pw.Document pdf,
  }) async {
    final bytes = await pdf.save(); // Generates the PDF document as Uint8List

    // Get the directory for saving the file
    final Directory directory;
    if (Platform.isIOS) {
      directory = await getApplicationDocumentsDirectory(); // App-specific, private
    } else {
      // For Android, getExternalStorageDirectory() is often used for user-visible files,
      // but it might require MANAGE_EXTERNAL_STORAGE permission on Android 11+.
      // getApplicationDocumentsDirectory() is safer and private to the app.
      // Or use getExternalCacheDirectories() or getTemporaryDirectory() for temporary files.
      directory = await getApplicationDocumentsDirectory(); // App-specific
      // If you want to save to a public folder like 'Downloads', you'll need more setup
      // and permissions, especially on newer Android versions.
      // Consider using `downloads_path_provider` or handling scoped storage.
    }

    final filePath = '${directory.path}/$name';
    final file = File(filePath);
    await file.writeAsBytes(bytes);

    return file;
  }

  static Future<void> openFile(File file) async {
    final url = file.path;
    // Before opening, you might want to check if a PDF viewer is available.
    // open_filex can return a result indicating if it could open the file.
    OpenFile.open(url).then((result) {
      if (result.type != ResultType.done) {
        // Handle error, e.g., show a snackbar "No PDF viewer found"
        print('Could not open file: ${result.message}');
      }
    });
  }

  // (Optional) Permission handling
  static Future<bool> requestPermission(Permission permission) async {
  if (await permission.isGranted) {
    return true;
  } else {
    var result = await permission.request();
    return result == PermissionStatus.granted;
  }
}
}