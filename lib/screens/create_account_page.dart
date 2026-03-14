import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scanalyze/constants.dart';
import 'package:scanalyze/controllers/custom_auth_provider.dart';
import 'package:scanalyze/controllers/user_data_providers.dart';
import 'package:scanalyze/model/user_model.dart';
import 'package:scanalyze/pickImage.dart';
import 'package:scanalyze/widgets/custom_Text_Field.dart';
import 'package:scanalyze/widgets/custom_elevated_button.dart';

class CreateAccountPage extends StatefulWidget {

  String? phoneNumber;

  CreateAccountPage({super.key,this.phoneNumber});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {

  TextEditingController createUsernameController = TextEditingController();
  TextEditingController createEmailController = TextEditingController();
  TextEditingController createPhoneNumberController = TextEditingController();
  TextEditingController createPasswordController = TextEditingController();
  TextEditingController createConfirmPasswordController = TextEditingController();
  ImagePickerService imagePickerService = ImagePickerService();


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white38,
        title: Text('Create Account',
          style:AppTextStyles.headingTextStyle,
        )
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              height: MediaQuery.of(context).size.height * 0.9,
              width: MediaQuery.of(context).size.width,
              // color: Colors.red,
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Stack(
                    children: [
                      Center(
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: CircleAvatar(
                              radius: 55,
                              child: Image.asset('assets/dummy_profile.png'),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: MediaQuery.of(context).size.width * 0.32,
                        child: IconButton.filledTonal(
                          onPressed: (){
                            customBottomSheet();
                            ///add image picker
                          },
                          icon: Icon(Icons.edit),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Username',
                        style: AppTextStyles.textBoxLabelTextStyle,
                      ),
                      CustomTextField(
                        controller: createUsernameController,
                        hintText: 'Username',
                        inputType: TextInputType.text,
                        maxWords: 10,
                        isEnabled: true,
                      ),
                    ],
                  ),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Email',
                        style: AppTextStyles.textBoxLabelTextStyle,
                      ),
                      CustomTextField(
                        controller: createEmailController,
                        hintText: 'Email',
                        inputType: TextInputType.text,
                        maxWords: 10,
                        isEnabled: true,
                      ),
                    ],
                  ),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Phone Number',
                        style: AppTextStyles.textBoxLabelTextStyle,
                      ),
                      Row(
                        children: [
                          Expanded(
                            flex: 1,
                            child: CustomTextField(
                              controller: createPhoneNumberController,
                              hintText: '+44',
                              inputType: TextInputType.text,
                              maxWords: 10,
                              isEnabled: false,
                            ),
                          ),
                          SizedBox(
                            width: 20,
                          ),
                          Expanded(
                            flex: 4,
                            child: CustomTextField(
                              controller: createPasswordController,
                              hintText: widget.phoneNumber == null ? 'Phone Number' : widget.phoneNumber!,
                              inputType: TextInputType.text,
                              maxWords: 10,
                              isEnabled: true,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Password',
                        style: AppTextStyles.textBoxLabelTextStyle,
                      ),
                      CustomTextField(
                        controller: createPasswordController,
                        hintText: 'Password',
                        inputType: TextInputType.text,
                        maxWords: 10,
                        isEnabled: true,
                      ),
                    ],
                  ),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Confirm Password',
                        style: AppTextStyles.textBoxLabelTextStyle,
                      ),
                      CustomTextField(
                        controller: createConfirmPasswordController,
                        hintText: 'Confirm Password',
                        inputType: TextInputType.text,
                        maxWords: 10,
                        isEnabled: true,
                      ),
                    ],
                  ),

                  CustomElevatedButton(
                    customButtonStyle: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    customWidget: Text('Create Account',
                      style: AppTextStyles.buttonTitleText,
                    ),
                    onTap: () {

                      UserModel user = UserModel(
                        // imageUrl: ,
                        name: createUsernameController.text,
                        email: createEmailController.text,
                        phoneNumber: createPhoneNumberController.text,
                        password: createConfirmPasswordController.text,
                      );

                      Provider.of<UserDataProvider>(context,listen: false).addUserToFirestore(user);
                      Provider.of<CustomAuthProvider>(context,listen: false).login();
                    },
                  )


                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  customBottomSheet(){
    showModalBottomSheet<void>(
        context: context,
        isDismissible: false,
        builder: (BuildContext context)
        {
          return Container(
            height: 230,
            padding: EdgeInsets.all(10),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: <Widget>[

                  Container(
                    height: 5,
                    width: 50,
                    decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.circular(cardBorderRadius)
                    ),
                  ),

                  GestureDetector(
                    onTap: () async{
                      // if(await Permission.camera.isDenied){
                      //   Permission.camera.request();
                      // }else {
                      imagePickerService.clickImage();
                      Navigator.pop(context);

                      // }
                    },
                    child: ListTile(
                      leading: Icon(CupertinoIcons.camera),
                      title: Text('Capture now',
                        style: AppTextStyles.textBoxLabelTextStyle,
                      ),
                    ),
                  ),
                  Divider(
                    indent: 10,
                    endIndent: 10,
                  ),
                  GestureDetector(
                    onTap: () async{
                      // if(await Permission.mediaLibrary.isDenied){
                      //   Permission.mediaLibrary.request();
                      // }else {
                      imagePickerService.pickImage  ();
                      Navigator.pop(context);

                      // }
                    },
                    child: ListTile(
                      leading: Icon(Icons.image_outlined),
                      title: Text('Gallery',
                        style: AppTextStyles.textBoxLabelTextStyle,
                      ),
                    ),
                  ),
                  Divider(
                    indent: 10,
                    endIndent: 10,
                  ),
                  GestureDetector(
                    onTap: (){
                      Navigator.pop(context);
                    },
                    child: ListTile(
                      leading: Icon(Icons.close),
                      title: Text('Cancel',
                        style: AppTextStyles.textBoxLabelTextStyle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
    );
  }

}
