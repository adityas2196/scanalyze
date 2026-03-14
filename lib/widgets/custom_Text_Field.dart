import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomTextField extends StatefulWidget {

  TextEditingController controller;
  String hintText;
  TextInputType inputType;
  int maxWords;
  bool isEnabled;


  CustomTextField({super.key,required this.controller,required this.hintText, required this.inputType, required this.maxWords,required this.isEnabled});

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      keyboardType: widget.inputType,
      decoration: InputDecoration(
          hintText: widget.hintText,
          counterText: '',
          border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),

        )
      ),
    );
  }
}
