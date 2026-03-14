
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:scanalyze/constants.dart';
import 'package:scanalyze/widgets/custom_Text_Field.dart';

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {

  TextEditingController currentPasswordController = TextEditingController();
  TextEditingController newPasswordController = TextEditingController();
  TextEditingController confirmNewPasswordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Change Password',
          style:AppTextStyles.headingTextStyle,
        ),
      ),
      body: Container(
        padding: EdgeInsets.only(
          right: 18,
          left: 18,
          bottom: 20

        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              height: 500,
              // color: Colors.red,
              alignment: Alignment.topCenter,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 30,
                  ),

                  Text('Current Password',
                    style: GoogleFonts.quicksand(
                        fontSize: 18
                    ),
                  ),
                  CustomTextField(
                    controller: currentPasswordController,
                    hintText: 'Current Password',
                    inputType: TextInputType.text,
                    maxWords: 10,
                    isEnabled: true,
                  ),

                  SizedBox(
                    height: 30,
                  ),

                  Text('New Password',
                    style: GoogleFonts.quicksand(
                        fontSize: 18
                    ),
                  ),
                  CustomTextField(
                    controller: newPasswordController,
                    hintText: 'New Password',
                    inputType: TextInputType.text,
                    maxWords: 10,
                    isEnabled: true,
                  ),
                  SizedBox(
                    height: 30,
                  ),

                  Text('Confirm New Password',
                    style: GoogleFonts.quicksand(
                        fontSize: 18
                    ),
                  ),
                  CustomTextField(
                    controller: confirmNewPasswordController,
                    hintText: 'Confirm New Password',
                    inputType: TextInputType.text,
                    maxWords: 10,
                    isEnabled: true,
                  ),
                ],
              ),
            ),
            
            ElevatedButton(onPressed: (){}, child: Text('Submit')),

          ],
        ),
      ),
    );
  }
}
