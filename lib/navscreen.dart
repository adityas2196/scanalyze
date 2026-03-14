import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:scanalyze/constants.dart';
import 'package:scanalyze/controllers/user_data_providers.dart';
import 'package:scanalyze/model/user_model.dart';
import 'package:scanalyze/screens/extracted_Text.dart';
import 'package:scanalyze/screens/home_page.dart';
import 'package:scanalyze/screens/profile_page.dart';
import 'package:scanalyze/screens/receipt_scanner.dart';




class NavScreen extends StatefulWidget {

  String? email;

  NavScreen({super.key,this.email});

  @override
  State<NavScreen> createState() => _NavScreenState();
}

class _NavScreenState extends State<NavScreen> {

  int selectedIndex = 0;

  bool isBack = false;

  String extractedText = '';
  final ImagePicker _picker = ImagePicker();
  XFile? image; // To store the picked image


  void onItemTapped(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  Future<void> pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery); // Or ImageSource.camera
      if (pickedFile != null) {
        setState(() {
          image = pickedFile;
        });
        extractText(image);

      }
    } catch (e) {
      print('Error picking image: $e');
    }
  }
  Future<void> captureImage() async {
    try {
      final XFile? capturedFile = await _picker.pickImage(source: ImageSource.camera); // Or ImageSource.camera
      if (capturedFile != null) {
        setState(() {
          image = capturedFile;
        });

        extractText(image);

      }
    } catch (e) {
      print('Error picking image: $e');
    }
  }

  Future<void> extractText(XFile? image) async {
    if (image == null) return;

    final inputImage = InputImage.fromFile(File(image.path));
    final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin); // Specify script if known

    try {
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
      setState(() {
        extractedText = recognizedText.text;
      });

      print('extracted text from image $extractedText');


      Navigator.push(context, MaterialPageRoute(builder: (context)=> ExtractedText(text: extractedText)));


    } catch (e) {
      print('Error extracting text: $e');
      setState(() {
        extractedText = 'Error: $e';
      });
    } finally {
      textRecognizer.close(); // Important: Close the recognizer when done
    }
  }
  UserDataProvider userDataProvider = UserDataProvider();


  @override
  void initState() {
    super.initState();

    userDataProvider = Provider.of<UserDataProvider>(context, listen: false);

    // userDataProvider.fetchUserDataByEmail(UserModel.);

  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Center(
          child: indexedItems.elementAt(selectedIndex),
        ),
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.grey.shade300,
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
          currentIndex: selectedIndex,
          unselectedItemColor: Colors.black,
          selectedItemColor: Colors.amber[800],
          onTap: onItemTapped,
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: FloatingActionButton(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28)
          ),
          onPressed: (){
            navigateToNextPage(context, ReceiptScanner());
          },
          child: Icon(Icons.document_scanner),
        ),
      ),
    );
  }


  List<Widget> indexedItems = [
    HomePage(),
    ProfilePage()
  ];

}
