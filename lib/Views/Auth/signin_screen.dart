// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:modula/Views/Drawer/Drawer.dart';
import 'package:modula/Model/utils/utils.dart';
import 'package:modula/Model/widgets/my_textfield.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:get/get.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';
import '../../Controller/Controllers.dart';
import '../../Model/utils/session_manager.dart';
import 'signup_screen.dart';
import 'package:google_fonts/google_fonts.dart';

class SignIn extends StatefulWidget {
  const SignIn({super.key});

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  String displayName = '';
  bool isloading = false;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final _auth = FirebaseAuth.instance;
  final ProfileController profileController = Get.put(ProfileController());

  Future<void> _signInWithGoogle(BuildContext context) async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser != null) {
        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;
        final AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        await _auth.signInWithCredential(credential);
        displayName = googleUser.displayName ?? '';
        profileController.setUserName(displayName);

        print('google user name : $displayName');

        // After successful sign-in, navigate to the DashboardScreen
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) => MainWidget()));
      }
    } catch (e) {
      print("Error signing in with Google: $e");
      // Handle sign-in error (show error message, etc.)
    }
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
                  style: GoogleFonts.mulish(
                    fontSize: 17.5.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'By Disruptive AI',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.mulish(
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
              stops: [0.1, 0.25, 0.6],
              colors: [
                Colors.black,
                Color.fromARGB(255, 65, 3, 94),
                Colors.black,
              ],
            )),
            child: Padding(
              padding: EdgeInsets.fromLTRB(10.w, 15.h, 10.w, 0.h),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Center(
                            child: CircleAvatar(
                          radius: 40.sp,
                          backgroundColor: Color.fromARGB(28, 255, 255, 255),
                          child: CircleAvatar(
                              radius: 36.sp,
                              backgroundColor:
                                  Color.fromARGB(37, 255, 255, 255),
                              child: CircleAvatar(
                                radius: 32.sp,
                                backgroundColor:
                                    Color.fromARGB(52, 255, 255, 255),
                              )),
                        )),
                        Center(
                          child: Image.asset(
                            'assets/merc.png',
                            height: 19.h,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 3.h),
                    GradientText(
                      'Let’s sign you in',
                      style: GoogleFonts.mulish(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.2,
                      ),
                      colors: [
                        Color(0xff924FFF),
                        Color(0xffD61672),
                        Color(0xffF442B5),
                        Color(0xff899CFF),
                      ],
                    ),
                    SizedBox(height: 3.h),
                    MyTextField(
                      labelText: 'Email',
                      controller: emailController,
                    ),
                    SizedBox(height: 1.5.h),
                    MyTextField(
                      labelText: 'Password',
                      controller: passwordController,
                      suffixIcon: Image.asset('assets/eye.png'),
                      obscureText: true,
                      obscureTextInitially: true,
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Don’t have an account?',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.mulish(
                            fontSize: 14.5.sp,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 1.5.w),
                        MaterialButton(
                            padding: EdgeInsets.all(0),
                            minWidth: 5.w,
                            onPressed: () {
                              Get.to(SignUp());
                            },
                            child: Text(
                              'Register',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.mulish(
                                fontSize: 14.5.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            )),
                      ],
                    ),
                    GestureDetector(
                      onTap: () async {
                        try {
                          setState(() {
                            isloading = true;
                          });
                          await FirebaseAuth.instance
                              .signInWithEmailAndPassword(
                                  email: emailController.text,
                                  password: passwordController.text)
                              .then((value) {
                            setState(() {
                              isloading = false;
                            });
                            SessionManager().userId =
                                value.user!.uid.toString();

                            Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => MainWidget(),
                                ),
                                (route) => false);
                          });
                        } catch (e) {
                          setState(() {
                            isloading = false;
                          });
                          Utils().showToast(e.toString());
                        }
                      },
                      child: Center(
                        child: Container(
                          height: 6.h,
                          width: 67.w,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              color: Color(0xff41035E),
                              borderRadius: BorderRadius.circular(33.sp)),
                          child: isloading
                              ? CircularProgressIndicator()
                              : Text(
                                  'Sign In',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.mulish(
                                    fontSize: 16.sp,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ]),
            ),
          ),
        ],
      ),
    );
  }
}
