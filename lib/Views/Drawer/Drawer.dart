// ignore_for_file: unnecessary_const, prefer_const_constructors, prefer_const_literals_to_create_immutables
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:modula/Views/Auth/signin_screen.dart';
import 'package:modula/Views/Screens/Privacy.dart';
import 'package:modula/Views/Screens/dashboard_screen.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:kf_drawer/kf_drawer.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:modula/Views/Screens/Profile.dart';
import 'package:modula/Controller/Controllers.dart';
import 'package:get/get.dart';
import 'dart:io';
import 'package:modula/Views/Screens/Privacy.dart';
import 'package:modula/Views/Screens/TermsCondition.dart';

import '../../Model/utils/session_manager.dart';

class MainWidget extends StatefulWidget {
  MainWidget({Key? key}) : super(key: key);

  @override
  _MainWidgetState createState() => _MainWidgetState();
}

class _MainWidgetState extends State<MainWidget> with TickerProviderStateMixin {
  late KFDrawerController _drawerController;
  String _accountName = '';
  String _accountEmail = '';
  final ProfileController profileController = Get.put(ProfileController());

  @override
  void initState() {
    super.initState();
    _drawerController = KFDrawerController(
      initialPage: DashboardScreen(),
      items: [
        KFDrawerItem.initWithPage(
          text: Text(
            'Home',
            style: GoogleFonts.montserrat(
              fontSize: 15.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          icon: Image.asset('assets/ic1.png'),
          page: DashboardScreen(),
        ),
        KFDrawerItem.initWithPage(
          text: Text(
            'Profile',
            style: GoogleFonts.montserrat(
              fontSize: 15.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          icon: Image.asset('assets/ic2.png'),
          page: Profile(),
        ),
        KFDrawerItem.initWithPage(
          text: Text(
            'Privacy',
            style: GoogleFonts.montserrat(
              fontSize: 15.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          page: Privacy(),
          icon: Image.asset('assets/ic3.png'),
        ),
        KFDrawerItem.initWithPage(
          text: Text(
            'Terms and Conditions',
            style: GoogleFonts.montserrat(
              fontSize: 15.sp,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
          page: TermsConditions(),
          icon: Image.asset('assets/ic4.png'),
        ),
      ],
    );
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _fetchUserDetails();
    }
  }

  Future<void> _fetchUserDetails() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (userDoc.exists) {
        final userData = userDoc.data()!;
        setState(() {
          _accountName = userData['username'];
          _accountEmail = userData['email'];
          // _userRole = userData['role'];
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: KFDrawer(
          decoration: BoxDecoration(color: Color(0xff471B5B)),
          borderRadius: 30.0,
          shadowBorderRadius: 30.0,
          menuPadding: EdgeInsets.all(10.0),
          scrollable: true,
          controller: _drawerController,
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(left: 5.w, top: 7.h),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        CircleAvatar(
                          radius: 36.5.sp,
                          backgroundColor: Color.fromARGB(28, 255, 255, 255),
                          child: CircleAvatar(
                              radius: 33.sp,
                              backgroundColor:
                                  Color.fromARGB(37, 255, 255, 255),
                              child: CircleAvatar(
                                radius: 29.sp,
                                backgroundColor:
                                    Color.fromARGB(52, 255, 255, 255),
                              )),
                        ),
                        Obx(() {
                          final image = profileController.image.value;
                          if (image != null) {
                            return Container(
                              width: 9.h,
                              height: 9.h,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                image: DecorationImage(
                                  fit: BoxFit.cover,
                                  image: FileImage(File(image!.path)),
                                ),
                              ),
                            );
                          } else {
                            return CircleAvatar(
                              radius: 4.5.h,
                              child: Image.asset("assets/pfp.png"),
                            );
                          }
                        }),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    Text(_accountName,
                        style: GoogleFonts.mulish(
                            textStyle: TextStyle(
                                color: Colors.white,
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w700))),
                  ],
                ),
              ),
              SizedBox(height: 7.h),
            ],
          ),
          footer: Align(
            alignment: Alignment.centerLeft,
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.only(left: 2.8.w),
                  child: MaterialButton(
                    minWidth: 10.w,
                    padding: EdgeInsets.all(0),
                    onPressed: () async {
                      final GoogleSignIn _googleSignIn = GoogleSignIn();
                      try {
                        // Sign out the user from Firebase.
                        await FirebaseAuth.instance
                            .signOut()
                            .then((value) async {
                          await _googleSignIn.signOut();
                          SessionManager().userId = "";
                        });

                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => SignIn()),
                          (route) => false,
                        );
                      } catch (e) {}
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset('assets/ic5.png'),
                        SizedBox(width: 2.w),
                        Text(
                          'Log Out',
                          style: GoogleFonts.montserrat(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
