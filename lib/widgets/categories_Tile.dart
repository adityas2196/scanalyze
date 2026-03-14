
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CategoriesTile extends StatefulWidget {

  String categoriesTitle;

  CategoriesTile({super.key,required this.categoriesTitle});

  @override
  State<CategoriesTile> createState() => _CategoriesTileState();
}

class _CategoriesTileState extends State<CategoriesTile> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 150,
            width: 150,
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28)
              ),
              color: Colors.yellow.shade100,
              child: Image.asset('assets/folder.png'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(widget.categoriesTitle,
              style: GoogleFonts.quicksand(
                  fontSize: 18,
                  fontWeight: FontWeight.w700
              ),
            ),
          )

        ],
      ),
    );
  }
}
