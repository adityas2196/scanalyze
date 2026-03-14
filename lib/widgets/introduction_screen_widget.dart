import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class IntroductionScreenWidget extends StatefulWidget {

  String screenImageUrl;
  String screenTitle;
  String screenSubTitle;

  IntroductionScreenWidget({super.key,required this.screenImageUrl,required this.screenTitle,required this.screenSubTitle});

  @override
  State<IntroductionScreenWidget> createState() => _IntroductionScreenWidgetState();
}

class _IntroductionScreenWidgetState extends State<IntroductionScreenWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.symmetric(horizontal: 10),
      color: Colors.white,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 50,
                width: 50,
                child: Card(
                  elevation: 0,
                  color: Colors.white,
                  child: Image.asset('assets/logo.png',
                    fit: BoxFit.cover,
                    color: Colors.black,
                  )
                ),
              ),

              Text('Scanalyze',
                style: GoogleFonts.quicksand(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              )
            ],
          ),
          Container(
            height: 300,
            child: Image.asset(widget.screenImageUrl),
          ),
          Container(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.screenTitle,
                  style: GoogleFonts.quicksand(
                    fontWeight: FontWeight.w600,
                    fontSize: 20
                  ),
                ),
                SizedBox(
                  height: 10,
                ),
                Text(widget.screenSubTitle,
                  style: GoogleFonts.quicksand(
                    fontWeight: FontWeight.w400,
                    fontSize: 16
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
