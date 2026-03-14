
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import 'package:scanalyze/constants.dart';
import 'package:scanalyze/controllers/user_data_providers.dart';
import 'package:scanalyze/model/receipt_model.dart';
import 'package:scanalyze/screens/categorized_receipts_screen.dart';
import 'package:scanalyze/widgets/categories_Tile.dart';
import 'package:scanalyze/widgets/recent_scans_tile.dart';

import '../controllers/receipt_provider.dart';


class HomePage extends StatefulWidget {
  const HomePage({super.key});



  @override
  State<HomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<HomePage> {

  DateTime currentDate = DateTime.now();

  String formattedDate = '';

  String? selectedSortOption;
  final List<String> sortOptions = [
    'By modified date',
    'By modified time',
    'By name A - Z',
    'By name Z - A',
  ];

  ReceiptProvider provider = ReceiptProvider();
  TextEditingController searchController = TextEditingController();

  List<String> categoriesTitle = [
    'All Receipts',
    'Grocery',
    'Clothing',
    'Accessories',
    'Food Items',
    'Electronics',
  ];

  @override
  void initState() {
    super.initState();

    formattedDate = DateFormat('dd MMM yyyy').format(currentDate);

    provider = Provider.of<ReceiptProvider>(context,listen: false);

    provider.getReceipts();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text('Scanalyze',
          style: AppTextStyles.appBarTextStyle,
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              height: 70,
              child: Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: TextFormField(
                        controller: searchController,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(28)
                          )
                        ),
                        onChanged: (value) {
                          setState(() {
                            value = searchController.text;
                          });
                        }
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: (){},
                    icon: Icon(Icons.search),
                  ),
                  IconButton(
                    onPressed: (){
                      customBottomSheet(context);
                    },
                    icon: Icon(Icons.tune),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              height: 240,
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Categories',
                    style: AppTextStyles.headingTextStyle
                  ),

                  Container(
                    height: 200,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      shrinkWrap: true,
                      primary: true,
                      itemCount: categoriesTitle.length,
                      itemBuilder: (BuildContext context, int index) {
                        return GestureDetector(
                          onTap: (){
                            navigateToNextPage(context, CategorizedReceiptsScreen(title: categoriesTitle[index]));
                          },
                          child: CategoriesTile(categoriesTitle: categoriesTitle[index],),
                        );
                        },
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              height: MediaQuery.of(context).size.height,
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Recent Scans',
                    style: GoogleFonts.quicksand(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Expanded(
                    // child: Container(),
                    child: StreamBuilder<List<ReceiptModel>>(
                      stream: provider.getReceipts(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return Column(
                            children: [
                              Container(
                                height: 200,
                                alignment: Alignment.center,
                                child: Text("No receipts found"),
                              ),
                            ],
                          );
                        }

                        final receipts = snapshot.data!;
                        return ListView.builder(
                          itemCount: receipts.length,
                          shrinkWrap: true,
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
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  customBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.35,
          child: Column(
            children: [

              SizedBox(height: 10,),

              Text('Sort',
                style: AppTextStyles.headingTextStyle,
              ),

              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: sortOptions.length,
                  itemBuilder: (context, index) {
                    return ListTile(
                      title: Text(sortOptions[index]),
                      onTap: () {
                        context.read<ReceiptProvider>().sortReceipts(index);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
