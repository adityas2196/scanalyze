
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:rflutter_alert/rflutter_alert.dart';
import 'package:scanalyze/constants.dart';
import 'package:scanalyze/controllers/custom_auth_provider.dart';
import 'package:scanalyze/controllers/user_data_providers.dart';
import 'package:scanalyze/model/user_model.dart';
import 'package:scanalyze/navscreen.dart';
import 'package:scanalyze/screens/create_account_page.dart';
import 'package:scanalyze/screens/introduction_screen.dart';
import 'package:scanalyze/screens/phone_login_page.dart';
import 'package:scanalyze/widgets/custom_Text_Field.dart';
import 'package:scanalyze/widgets/custom_elevated_button.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  TextEditingController usernameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  late UserDataProvider userDataProvider;

  @override
  void initState() {
    super.initState();

    userDataProvider = Provider.of<UserDataProvider>(context, listen: false);
  }
  Future<void> handleGoogleSignIn() async {

    setState(() {
      isGoogleSigningIn = true;
    });

    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser != null) {
        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
        final OAuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );



        await FirebaseAuth.instance.signInWithCredential(credential);

        UserModel newGoogleUser = UserModel(
          imageUrl: googleUser.photoUrl!,
          name: googleUser.displayName,
          email: googleUser.email,
          password: null,
        );

        Provider.of<UserDataProvider>(context, listen: false).addUserToFirestore(newGoogleUser);

        Provider.of<CustomAuthProvider>(context,listen: false).login();

        Navigator.push(context, MaterialPageRoute(builder: (context)=> IntroductionScreen()));
        // Handle successful sign-in

      } else {
        print('Google sign-in canceled.');
        // Handle sign-in cancellation

      }
    } catch (error) {
      print('Error signing in: $error');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error signing in. Please try again.')),
      );
    } finally {
      setState(() {
        isGoogleSigningIn = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white38,
        title: Text('Scanalyze',
          style:AppTextStyles.headingTextStyle,
        ),
        centerTitle: true,
      ),
      body: CustomScrollView(
        shrinkWrap: true,
        physics: NeverScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              height: 500,
              // color: Colors.red,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    radius: 55,
                    // backgroundColor: Colors.black54,
                    child: Image.asset('assets/logo.png',fit: BoxFit.contain,color: Colors.black,width: 140,),

                  ),
                  SizedBox(
                    height: 20,
                  ),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Username',
                        style: AppTextStyles.textBoxLabelTextStyle,
                      ),
                      CustomTextField(
                        controller: usernameController,
                        hintText: 'Username',
                        inputType: TextInputType.text,
                        maxWords: 10,
                        isEnabled: true,
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 20,
                  ),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Password',
                        style: AppTextStyles.textBoxLabelTextStyle,
                      ),
                      CustomTextField(
                        controller: passwordController,
                        hintText: 'Password',
                        inputType: TextInputType.text,
                        maxWords: 10,
                        isEnabled: true,
                      ),
                    ],
                  ),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: (){},
                      child: Text('Forgot Password?',
                        style: AppTextStyles.textBoxLabelTextStyle,
                      ),

                    ),
                  ),

                  CustomElevatedButton(
                    customButtonStyle: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    customWidget: Text('Login',
                      style: AppTextStyles.buttonTitleText,
                    ),
                    onTap: () async{

                      // if(usernameController.text.isEmpty || passwordController.text.isEmpty){
                      //   customAlert(
                      //    AlertType.error,
                      //     'Missing data',
                      //     'Please enter valid credentials',
                      //     () {
                      //       Navigator.pop(context);
                      //
                      //     },
                      //   );
                      // }
                      // else {
                      //
                      //   await Provider.of<CustomAuthProvider>(context,listen: false).login();
                      //
                      //
                      //   await Provider.of<UserDataProvider>(context, listen: false).checkUserExists(usernameController.text, passwordController.text).then((value){
                      //     Navigator.push(context, MaterialPageRoute(builder: (context)=> NavScreen()));
                      //   });
                      //
                      //
                      // }

                      navigateToNextPage(context, IntroductionScreen());
                    },
                  )


                ],
              ),
            ),

          ),
          SliverToBoxAdapter(
            child: Container(
              height: 300,
              // color: Colors.green,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Stack(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Divider(
                          indent: 20,
                          endIndent: 20,
                        ),
                      ),
                      Center(
                        child: Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8.0),
                            child: Text('OR',
                              style: AppTextStyles.textBoxLabelTextStyle,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      CustomElevatedButton(
                        customButtonStyle: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: CircleBorder(),
                        ),
                        customWidget: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28)
                          ),
                          child: Image.asset('assets/phone_icon.png',
                            fit: BoxFit.contain,
                            height: 40,
                            width: 20,
                            color: Colors.white,
                          ),
                        ),
                        onTap: (){
                          navigateToNextPage(context, PhoneLoginPage());
                        },
                      ),
                      CustomElevatedButton(
                        customButtonStyle: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: CircleBorder(),
                        ),
                        customWidget: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28)
                          ),
                          child: Image.asset('assets/google.png',
                            fit: BoxFit.contain,
                            height: 40,
                            width: 20,
                            // color: Colors.white,
                          ),
                        ),
                        onTap: (){
                          handleGoogleSignIn();
                        },
                      ),
                    ],
                  ),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Don\'t have an account?',
                        style: AppTextStyles.textBoxLabelTextStyle,
                      ),
                      TextButton(onPressed: (){
                        navigateToNextPage(context, CreateAccountPage(phoneNumber: null,));
                      }, child: Text('Sign Up',
                        style: AppTextStyles.textBoxLabelTextStyle,
                      ))
                    ],
                  )

                ],
              ),
            ),
          )
        ],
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


  void checkLoginStatus() {
    if (isLoggedIn()) {
      final User? currentUser = getCurrentUser();
      if (currentUser != null) {
        print('User is logged in. User ID: ${currentUser.uid}');
        // Access other user properties like currentUser.email, etc.
      } else {
        print('User is logged in, but current user is null. This should not happen');
      }

    } else {
      print('User is not logged in.');
    }
  }

  bool isLoggedIn() {
    final FirebaseAuth auth = FirebaseAuth.instance;
    final User? user = auth.currentUser;
    return user != null;
  }

  User? getCurrentUser(){
    final FirebaseAuth auth = FirebaseAuth.instance;
    return auth.currentUser;

  }

}
