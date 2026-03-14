import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:scanalyze/controllers/receipt_provider.dart';
import 'package:scanalyze/model/receipt_model.dart';
import 'package:scanalyze/widgets/recent_scans_tile.dart';

class CategorizedReceiptsScreen extends StatefulWidget {
  String title;

  CategorizedReceiptsScreen({super.key,required this.title});

  @override
  State<CategorizedReceiptsScreen> createState() => _CategorizedReceiptsScreenState();
}

class _CategorizedReceiptsScreenState extends State<CategorizedReceiptsScreen> {

  late ReceiptProvider provider;

  @override
  void initState() {
    super.initState();
    provider = Provider.of<ReceiptProvider>(context,listen: false);

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: StreamBuilder<List<ReceiptModel>>(
        stream: provider.getReceipts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No receipts found"));
          }

          final receipts = snapshot.data!;
          return ListView.builder(
            itemCount: receipts.length,
            itemBuilder: (context, index) {
              final r = receipts[index];
              final formattedReceiptDate = DateFormat('dd-MM-yyyy').format(r.date);
              return RecentScansTile(
                imageUrl: r.imageUrl,
                title: r.vendor,
                receiptDate: formattedReceiptDate,
                onTapForSave: () async{
                  print(r.pdfUrl);


                  provider.downloadPdfFromUrlAndShare(r.pdfUrl);
                },
                onTapForShare: (){
                  provider.downloadPdfFromUrlAndShare(r.pdfUrl);

                },
              );
            },
          );
        },
      ),
    );
  }
}
