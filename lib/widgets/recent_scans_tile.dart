import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class RecentScansTile extends StatefulWidget {
  String title;
  String receiptDate;
  String imageUrl;
  Function() onTapForSave;
  Function() onTapForShare;

  RecentScansTile({super.key, required this.imageUrl,required this.title,required this.receiptDate,required this.onTapForSave,required this.onTapForShare});

  @override
  State<RecentScansTile> createState() => _RecentScansTileState();
}

class _RecentScansTileState extends State<RecentScansTile> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 120,
      width: 200,
      child: Card(
        child: Row(
          children: [
            Container(
              height: 100,
              width: 80,
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                image: DecorationImage(image: Image.network(widget.imageUrl).image)
              ),
          ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Text(widget.title,
                    Text('TESCO',
                      style: GoogleFonts.quicksand(
                          fontSize: 16,
                          fontWeight: FontWeight.w700
                      ),
                    ),
                    Text(widget.receiptDate,
                      style: GoogleFonts.quicksand(
                          fontSize: 10,
                          fontWeight: FontWeight.w700
                      ),
                    ),
                    Container(
                      // color: Colors.blue,
                      child: Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                  elevation: 0,
                                  padding: EdgeInsets.zero
                                // padding: EdgeInsets.symmetric(horizontal: 4,vertical: 2)
                              ),
                              onPressed: widget.onTapForSave,
                              icon: Icon(Icons.print_outlined),
                              label: Text('Print',
                                style: GoogleFonts.quicksand(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 10,
                          ),
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                              ),
                              onPressed: widget.onTapForShare,
                              icon: Icon(Icons.share_outlined),
                              label: Text('Share',
                                style: GoogleFonts.quicksand(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12
                                ),
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 5,
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            ),
            Container(
                height: 100 ,
                // color: Colors.red,
                child: Column(
                  children: [
                    IconButton(onPressed: (){}, icon: Icon(Icons.more_vert)),
                  ],
                )),
          ],
        ),
      ),
    );
  }
}
