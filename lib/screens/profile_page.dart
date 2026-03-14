
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:scanalyze/constants.dart';
import 'package:scanalyze/controllers/custom_auth_provider.dart';
import 'package:scanalyze/controllers/user_data_providers.dart';
import 'package:scanalyze/screens/analysis_page.dart';
import 'package:scanalyze/screens/change_password.dart';
import 'package:scanalyze/screens/edit_profile.dart';
import 'package:scanalyze/screens/login_page.dart';
import 'package:scanalyze/screens/my_scans_page.dart';
import 'package:scanalyze/widgets/profile_list_tile.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text('Scanalyze',
          style:AppTextStyles.headingTextStyle,
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: IconButton.filledTonal(onPressed: (){
              Provider.of<CustomAuthProvider>(context, listen: false).logout();
              Provider.of<UserDataProvider>(context, listen: false).signOut();
              Navigator.push(context, MaterialPageRoute(builder: (context)=> LoginPage()));
            }, icon: Icon(Icons.logout_outlined)),
          )
        ],
      ),
      body: Consumer<UserDataProvider>(
        builder: (BuildContext context, value, Widget? child) {
          return value.user == null? Center(child: CircularProgressIndicator(),) : Container(
            width: MediaQuery.of(context).size.width,
            padding: EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Card(
                  shape: CircleBorder(),
                  margin: EdgeInsets.zero,
                  color: Colors.black,
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: CircleAvatar(
                      radius: 60,
                      backgroundImage:  Image.network(value.user!.imageUrl!).image,
                    ),
                  ),
                ),

                Column(
                  children: [
                    Text(value.user!.name!,
                      style: AppTextStyles.headingTextStyle,
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    Text(value.user!.email!,
                      style: GoogleFonts.quicksand(
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                  ],
                ),


                ProfileListTile(title: 'Edit Profile', icon: CupertinoIcons.profile_circled, onTap: (){
                  customNavigation(EditProfilePage(user: value.user!,));
                }),
                ProfileListTile(title: 'Analysis', icon: Icons.analytics_outlined, onTap: (){
                  customNavigation(AnalysisPage());
                }),
                ProfileListTile(title: 'My Scans', icon: Icons.document_scanner_outlined, onTap: (){
                  customNavigation(MyScansPage());

                }),
                ProfileListTile(title: 'Change Password', icon: CupertinoIcons.lock, onTap: (){
                  customNavigation(ChangePasswordPage());

                }),

                Container(
                  height: 10,
                ),

              ],
            ),
          );
        },
      ),
    );
  }


  void customNavigation(Widget customWidget){
    Navigator.push(context, MaterialPageRoute(builder: (context)=> customWidget));
  }
}
