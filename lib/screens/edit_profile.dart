
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:scanalyze/constants.dart';
import 'package:scanalyze/model/user_model.dart';
import 'package:scanalyze/pickImage.dart';
import 'package:scanalyze/widgets/custom_Text_Field.dart';
import 'package:scanalyze/widgets/custom_elevated_button.dart';

class EditProfilePage extends StatefulWidget {

  UserModel user;

  EditProfilePage({super.key,required this.user});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  TextEditingController editNameController = TextEditingController();
  TextEditingController editEmailController = TextEditingController();
  TextEditingController editPhoneNumberController = TextEditingController();
  TextEditingController editPasswordController = TextEditingController();
  TextEditingController editCnfPasswordController = TextEditingController();

  ImagePickerService imagePickerService = ImagePickerService();

  @override
  void initState() {
    super.initState();

    // imagePickerService.pickImageFromGallery().then((value) => setState(() {}));

    // requestPermissions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: (){
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back),
        ),
        centerTitle: true,
        title: Text('Edit Profile',
          style: GoogleFonts.ptSans(
              fontWeight: FontWeight.w700,
              fontSize: 22
          ),
        ),
      ),
      body: Container(
        width: MediaQuery.of(context).size.width,
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              height: 120,
              width: 120,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 55,
                      backgroundImage: widget.user.imageUrl == null ? Image.asset('assets/phone_icon.png').image : Image.file(File(widget.user.imageUrl!)).image,
                    ),
                  ),

                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: IconButton.filledTonal(
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                      ),
                      color: Colors.black,
                      onPressed: (){
                        customBottomSheet();
                      },
                      icon: Icon(CupertinoIcons.pencil),
                    ),
                  )
                ],
              ),
            ),

            CustomTextField(
              controller: editNameController,
              hintText: widget.user.name == null ? 'Name' : widget.user.name!,
              inputType: TextInputType.text,
              isEnabled: true,
              maxWords: 10,
            ),
            CustomTextField(
              controller: editEmailController,
              hintText: widget.user.email == null ? 'Email' : widget.user.email!,
              inputType: TextInputType.text,
              isEnabled: false,
              maxWords: 10,
            ),
            CustomTextField(
              controller: editPhoneNumberController,
              hintText: widget.user.phoneNumber == null ? 'Phone Number' : widget.user.phoneNumber!,
              inputType: TextInputType.number,
              isEnabled: true,
              maxWords: 10,
            ),
            CustomTextField(
              controller: editPasswordController,
              hintText: widget.user.password == null ? 'Password' : widget.user.password!,
              inputType: TextInputType.text,
              isEnabled: true,
              maxWords: 10,
            ),
            CustomTextField(
              controller: editCnfPasswordController,
              hintText: widget.user.password == null ? 'Confirm Password' : widget.user.password!,
              inputType: TextInputType.text,
              isEnabled: true,
              maxWords: 10,
            ),

            Container(
              width: MediaQuery.of(context).size.width,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green
                ),
                onPressed: (){
                  // Navigator.push(context, MaterialPageRoute(builder: (context)=> NavScreen()));
                },
                child: Text('Save Changes',
                  style: GoogleFonts.ptSans(
                      color: Colors.white
                  ),
                ),
              ),
            ),

          ],
        ),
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
                        style: GoogleFonts.ptSans(),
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
                      imagePickerService.pickImage();
                      Navigator.pop(context);

                      // }
                    },
                    child: ListTile(
                      leading: Icon(Icons.image_outlined),
                      title: Text('Gallery',
                        style: GoogleFonts.ptSans(),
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
                        style: GoogleFonts.ptSans(),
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
