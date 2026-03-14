import 'package:flutter/material.dart';

class CustomElevatedButton extends StatefulWidget {

  Widget customWidget;
  void Function() onTap;
  ButtonStyle? customButtonStyle;

  CustomElevatedButton({super.key,required this.customWidget,required this.onTap,this.customButtonStyle});

  @override
  State<CustomElevatedButton> createState() => _CustomElevatedButtonState();
}

class _CustomElevatedButtonState extends State<CustomElevatedButton> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      child: ElevatedButton(
        style: widget.customButtonStyle,
        onPressed: widget.onTap,
        child: widget.customWidget,
      ),
    );
  }
}
