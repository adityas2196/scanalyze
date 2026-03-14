import 'package:flutter/material.dart';

class ExtractedText extends StatefulWidget {
  
  String text;
  
  ExtractedText({super.key,required this.text});

  @override
  State<ExtractedText> createState() => _ExtractedTextState();
}

class _ExtractedTextState extends State<ExtractedText> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          height: 600,
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: Text(widget.text)),
              ],
            )),
      ),
    );
  }
}
