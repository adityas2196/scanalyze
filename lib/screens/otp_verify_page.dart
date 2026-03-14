import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pinput/pinput.dart';
import 'package:rflutter_alert/rflutter_alert.dart';
import 'package:scanalyze/constants.dart';
import 'package:scanalyze/screens/create_account_page.dart';
import 'package:scanalyze/screens/introduction_screen.dart';


class OtpVerifyPage extends StatefulWidget {
  String phoneNumber;
  String? verificationId;

  OtpVerifyPage({super.key,required this.phoneNumber, required this.verificationId});

  @override
  State<OtpVerifyPage> createState() => _OtpVerifyPageState();
}

class _OtpVerifyPageState extends State<OtpVerifyPage> {

  TextEditingController otpController = TextEditingController();
  int secondsRemaining = 30;
  Timer? timer;


  @override
  void initState() {
    super.initState();

    startTimer();
  }

  void startTimer() {
    timer = Timer.periodic(Duration(seconds: 30), (timer) {
      if (secondsRemaining > 0) {
        setState(() {
          secondsRemaining--;
        });
      } else {
        timer.cancel();
        // Timer finished, perform an action here
        print("Time's up!");
      }
    });
  }

  Future<void> verifyOTP() async {
    final credential = PhoneAuthProvider.credential(
      verificationId: widget.verificationId!,
      smsCode: otpController.text,
    );
    try {
      await FirebaseAuth.instance.signInWithCredential(credential);
      navigateToNextPage(context, CreateAccountPage(phoneNumber: widget.phoneNumber,));
      // customAlert(AlertType.success, 'Successful', 'Otp Verified', (){
      //   Navigator.pop(context);
      // });

    } catch (e) {
      print("OTP verification failed: $e");
     customAlert(AlertType.error, 'Wrong OTP', 'Please Enter valid OTP', (){
       Navigator.pop(context);
     });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green,
      body: Container(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Center(

                // color: Colors.blue,
                child: CircleAvatar(
                  radius: 55,
                  child: Text('W'),
                ),
              ),
            ),

            Expanded(
              child: Card(
                color: Colors.white,
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(cardBorderRadius),
                    topRight: Radius.circular(cardBorderRadius),
                  ),
                ),
                child: Container(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text('Login using phone number',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.headingTextStyle,
                      ),
                      Text('Please enter OTP sent on ${widget.phoneNumber}',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.subTitleTextStyle,
                      ),

                      Pinput(
                        length: 6,
                        controller: otpController,

                      ),

                      Text('00:$secondsRemaining',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.ptSans(
                          fontSize: 15,
                            fontWeight: FontWeight.w500,
                        )
                      ),


                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                        ),
                        onPressed: (){
                          verifyOTP();
                        },
                        child: Text('Verify OTP',
                          style: GoogleFonts.ptSans(
                              color: Colors.white
                          ),
                        ),
                      ),

                    ],
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );

  }
  customAlert(AlertType alertType,String alertTitle,String alertDesc,Function() onTap){
    Alert(
      context: context,
      type: alertType,
      title:alertTitle,
      desc: alertDesc,

      buttons: [
        DialogButton(
          child: Text(
            "Okay!",
            style: TextStyle(color: Colors.white, fontSize: 20),
          ),
          onPressed: onTap,
          width: 120,
        )
      ],
    ).show();
  }

}
