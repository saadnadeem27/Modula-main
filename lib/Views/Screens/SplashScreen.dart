// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:modula/Model/utils/session_manager.dart';
import 'package:modula/Views/Auth/signin_screen.dart';
import 'package:modula/Views/Drawer/Drawer.dart';
import 'package:modula/Views/Screens/Profile.dart';
import 'package:modula/Views/Screens/dashboard_screen.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:get/get.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser?.uid;
    print('user::$user');
    if (user != null) {
      SessionManager().userId = user.toString();
    }
    Timer(Duration(seconds: 5), () {
      if (SessionManager().userId == null) {
        //Get.off(SignIn());
        Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => SignIn(),
            ),
            (route) => false);
      } else {
        Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => MainWidget(),
            ),
            (route) => false);
        // Get.off(SignIn())!.then((value) {
        //   Get.off(DashboardScreen());
        // });
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        bottomNavigationBar: BottomAppBar(
          elevation: 0.0,
          clipBehavior: Clip.none,
          height: 9.h,
          color: Colors.black,
          child: Row(
            children: [
              SizedBox(width: 4.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Modula',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17.5.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'By Disruptive AI',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: Colors.white,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        body: ListView(
          padding: EdgeInsets.all(0),
          children: [
            Container(
              height: 100.h,
              width: 100.w,
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.2, 0.5, 0.75],
                colors: [
                  Colors.black,
                  Color.fromARGB(255, 65, 3, 94),
                  Colors.black,
                ],
              )),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Center(
                          child: CircleAvatar(
                        radius: 50.sp,
                        backgroundColor: Color.fromARGB(28, 255, 255, 255),
                        child: CircleAvatar(
                            radius: 45.5.sp,
                            backgroundColor: Color.fromARGB(37, 255, 255, 255),
                            child: CircleAvatar(
                              radius: 40.sp,
                              backgroundColor:
                                  Color.fromARGB(52, 255, 255, 255),
                            )),
                      )),
                      Center(
                        child: Image.asset(
                          'assets/mercc.png',
                          height: 28.h,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ));
  }
}
