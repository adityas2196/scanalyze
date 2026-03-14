import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ProfileListTile extends StatefulWidget {

  IconData icon;
  String title;
  Function() onTap;

  ProfileListTile({super.key,required this.title, required this.icon, required this.onTap});

  @override
  State<ProfileListTile> createState() => _ProfileListTileState();
}

class _ProfileListTileState extends State<ProfileListTile> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(widget.icon),
        ),
        title: Text(widget.title,
          style: GoogleFonts.quicksand(
            fontWeight: FontWeight.w700
          ),
        ),
        trailing: Icon(Icons.arrow_forward_ios),
      ),
    );
  }
}
