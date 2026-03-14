import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:scanalyze/constants.dart';
import 'package:scanalyze/controllers/receipt_provider.dart';
import 'package:scanalyze/model/receipt_model.dart';
import 'dart:io';
import 'package:scanalyze/widgets/custom_elevated_button.dart';


class ReceiptScanner extends StatefulWidget {
  const ReceiptScanner({super.key});

  @override
  State<ReceiptScanner> createState() => _ReceiptScannerState();
}

class _ReceiptScannerState extends State<ReceiptScanner> {

  Uint8List? pdfBytes;
  final ImagePicker picker = ImagePicker();
  late ReceiptProvider receiptProvider;
  String formattedDate = '';

  Future<void> pickImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      final imageFile = File(pickedFile.path);

      // Trigger provider scanning & saving
      final provider = Provider.of<ReceiptProvider>(context, listen: false);
      await provider.scanAndSaveReceipt(imageFile);

      receiptProvider.processReceipt(imageFile);

      // Create PDF preview (from image only for now, since provider also saves PDF to Firebase)
      final pdf = pw.Document();
      final imageBytes = await imageFile.readAsBytes();
      final pdfImage = pw.MemoryImage(imageBytes);
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (context) => pw.Center(child: pw.Image(pdfImage)),
        ),
      );
      final savedPdfBytes = await pdf.save();

      setState(() {
        pdfBytes = savedPdfBytes;
      });
    }
  }

  @override
  void initState() {
    super.initState();

    receiptProvider = Provider.of<ReceiptProvider>(context, listen: false);
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ReceiptProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Receipt'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Scan buttons
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: CustomElevatedButton(
              customWidget: Text('Scan Receipt'),
              onTap: () {
                customBottomSheet();
              },
            ),
          ),

          // Loading spinner
          if (provider.isLoading) Center(child: const CircularProgressIndicator()),

          // PDF Preview
          Expanded(
            child: pdfBytes == null
                ? const Center(child: Text("No PDF to display"))
                : PdfPreview(
              build: (format) => pdfBytes!,
              useActions: false,
              previewPageMargin: EdgeInsets.zero,
              initialPageFormat: PdfPageFormat.a4,
            ),
          ),

          const Divider(),

          // Saved receipts list
          Expanded(
            child: StreamBuilder<List<ReceiptModel>>(
              stream: provider.getReceipts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("No saved receipts"));
                }
                final receipts = snapshot.data!;

                return ListView.builder(
                  itemCount: receipts.length,
                  itemBuilder: (context, index) {
                    final receipt = receipts[index];

                    formattedDate = DateFormat('dd MMM yyyy').format(receipt.date);

                    return ListTile(
                      leading: Image.network(receipt.imageUrl, width: 50, height: 50, fit: BoxFit.cover),
                      title: Text('Tesco'),
                      subtitle: Text(
                        "$formattedDate - £${receipt.totalAmount.toStringAsFixed(2)}",
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.picture_as_pdf, color: Colors.red),
                        onPressed: () {
                          Printing.layoutPdf(onLayout: (_) async {
                            final pdfData = await NetworkAssetBundle(Uri.parse(receipt.pdfUrl))
                                .load(receipt.pdfUrl);
                            return pdfData.buffer.asUint8List();
                          });
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  customBottomSheet(){
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          height: 250,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [

              SizedBox(
                height: 10,
              ),

              Container(
                width: 50,
                height: 3,
                decoration: BoxDecoration(
                    color: Colors.grey,
                    borderRadius: BorderRadius.circular(28)
                ),
              ),

              SizedBox(
                height: 10,
              ),

              GestureDetector(
                onTap: () {
                  pickImage(ImageSource.camera);
                  Navigator.pop(context);

                },
                child: ListTile(
                  leading: Icon(CupertinoIcons.camera),
                  title: Text('Capture Receipt',
                    style: AppTextStyles.textBoxLabelTextStyle,
                  ),
                ),
              ),

              SizedBox(
                height: 10,
              ),


              GestureDetector(
                onTap: () {
                  pickImage(ImageSource.gallery);
                  Navigator.pop(context);
                },
                child: ListTile(
                  leading: Icon(Icons.browse_gallery_outlined),
                  title: Text('Pick Receipt',
                    style: AppTextStyles.textBoxLabelTextStyle,
                  ),
                ),
              ),

              SizedBox(
                height: 10,
              ),

              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: ListTile(
                  leading: Icon(Icons.close),
                  title: Text('Close',
                    style:AppTextStyles.textBoxLabelTextStyle,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

}