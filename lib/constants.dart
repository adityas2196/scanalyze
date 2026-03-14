
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextStyles{
  static final TextStyle appBarTextStyle = GoogleFonts.quicksand(
    fontSize: 24,
    fontWeight: FontWeight.w700,
  );
  static final TextStyle headingTextStyle = GoogleFonts.quicksand(
    fontSize: 24,
    fontWeight: FontWeight.w500,
  );
  static final TextStyle subTitleTextStyle = GoogleFonts.quicksand(
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );

  static final TextStyle textBoxLabelTextStyle = GoogleFonts.quicksand(
    fontSize: 14,
    fontWeight: FontWeight.w700,
  );

  static final TextStyle buttonTitleText = GoogleFonts.quicksand(
    color: Colors.white,
    fontWeight: FontWeight.bold,
  );
  
}

class AppColors{
  static final Color contentColorBlue = Colors.blue;
  static final Color mainTextColor1 = Colors.black;
  static final Color contentColorYellow = Colors.yellow;
  static final Color contentColorPurple = Colors.purple;
  static final Color contentColorGreen = Colors.green;


}

navigateToNextPage(BuildContext context, Widget nextPage){
  Navigator.push(context, MaterialPageRoute(builder: (context)=> nextPage));
}

double cardBorderRadius = 28;

bool isGoogleSigningIn = false;