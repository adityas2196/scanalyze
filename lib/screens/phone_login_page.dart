
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:rflutter_alert/rflutter_alert.dart';
import 'package:scanalyze/constants.dart';
import 'package:scanalyze/controllers/user_data_providers.dart';
import 'package:scanalyze/screens/otp_verify_page.dart';
import 'package:scanalyze/widgets/custom_Text_Field.dart';


class PhoneLoginPage extends StatefulWidget {
  const PhoneLoginPage({super.key});

  @override
  State<PhoneLoginPage> createState() => _PhoneLoginPageState();
}

class _PhoneLoginPageState extends State<PhoneLoginPage> {

  String countryCode = '+44';

  TextEditingController phoneNumberController = TextEditingController();
  TextEditingController countryCodeController = TextEditingController();
  String verification = '';
  bool otpSent = false;

  Future<void> sendOTP(String phoneNumber) async {
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: '$countryCode$phoneNumber',
      verificationCompleted: (PhoneAuthCredential credential) async {
        await FirebaseAuth.instance.signInWithCredential(credential);
        customAlert(AlertType.success, 'Success', 'Auto sign-in successful', (){});
        print("Auto sign-in successful");
      },
      verificationFailed: (FirebaseAuthException e) {
        print("Verification failed: ${e.message}");
        customAlert(AlertType.error, 'Error', 'Invalid phone number', (){
          Navigator.pop(context);
        });
      },
      codeSent: (String verificationId, int? resendToken) {
        setState(() {
          verificationId = verification;
          otpSent = true;
        });
        print("OTP sent");
        Navigator.push(context, MaterialPageRoute(builder: (context)=> OtpVerifyPage(phoneNumber: phoneNumberController.text,verificationId: verification)));

      },
      codeAutoRetrievalTimeout: (String verificationId) {
        verificationId = verificationId;
      },
    );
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
                  child: Image.asset('assets/logo.png',
                    color: Colors.black,
                    width: 150,
                  ),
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
                      Text('Please enter your country code and phone number',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.subTitleTextStyle,
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 60,
                            child: CustomTextField(
                              controller: countryCodeController,
                              hintText: countryCode,
                              inputType: TextInputType.none,
                              isEnabled: false, 
                              maxWords: 4,
                            ),
                          ),
                          SizedBox(width: 10,),
                          Expanded(
                            child: CustomTextField(
                              controller: phoneNumberController,
                              hintText: 'Phone Number',
                              inputType: TextInputType.number,
                              isEnabled: true, 
                              maxWords: 10,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                        ),
                        onPressed: (){
                          Provider.of<UserDataProvider>(context,listen: false);

                          sendOTP(phoneNumberController.text);

                        },
                        child: Text('Send OTP',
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
