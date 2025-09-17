// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables, use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:modula/Views/Screens/Sedan/Camera.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:flutter_swiper_view/flutter_swiper_view.dart';
import 'package:kf_drawer/kf_drawer.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gradient_borders/gradient_borders.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';
import 'package:modula/Controller/Controllers.dart';
import 'package:get/get.dart';
import 'SUV/Camera.dart';
import 'package:modula/Views/Screens/ViewAll.dart';
class DashboardScreen extends KFDrawerContent {
  final outputPath = Get.find<OutputPathController>().outputPath;
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List imagePath = [
    'assets/car1.jpg',
    'assets/car2.jpeg',
    'assets/car3.jpeg',
    'assets/car4.jpeg',
    'assets/car5.jpeg',
  ];
  String _accountName = '';
  String _accountEmail = '';
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final StoragePath = Get.find<OutputPathController>().outputPath;
  final ProfileController profileController = Get.put(ProfileController());
  bool _isExtractingFrames = false;
  String? _directoryName;
  List<String> _directories = [];
  final DirectoryController _directoryController =
      Get.put(DirectoryController());

  String? _getUserName() {
    final user = _auth.currentUser;
    if (user != null) {
      // Check if the user is signed in with Google
      if (user.providerData
          .any((userInfo) => userInfo.providerId == 'google.com')) {
        return user.displayName;
      } else {
        // If not signed in with Google, assume it's email/password authentication
        return user.email;
      }
    }
    return null;
  }

  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _fetchUserDetails();
    }
    _accountName = _getUserName() ?? "";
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

  Future<void> _showDirectoryNameDialogSUV() async {
    final textEditingController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            side: BorderSide(
              color: Color(0xff41035E),
              width: 4.sp,
            ),
            borderRadius: BorderRadius.all(Radius.circular(15.sp))),
        backgroundColor: Color.fromARGB(255, 23, 1, 34),
        title: Center(
          child: Text(
            'Enter Project Name',
            style: GoogleFonts.mulish(
              fontSize: 16.sp,
              fontWeight: FontWeight.w400,
              color: Colors.white,
            ),
          ),
        ),
        content: TextField(
          style: GoogleFonts.mulish(
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
          controller: textEditingController,
          decoration: InputDecoration(
            enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
              color: Color.fromARGB(95, 255, 255, 255),
            )),
            focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(
              color: Color.fromARGB(95, 255, 255, 255),
            )),
            hintText: 'Project Name',
            hintStyle: GoogleFonts.mulish(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              color: const Color.fromARGB(198, 255, 255, 255),
            ),
          ),
        ),
        actions: [
          MaterialButton(
            onPressed: () {
              setState(() {
                _directoryName = textEditingController.text;
              });
              _directoryController.setDirectoryName(textEditingController.text);
              Navigator.pop(context);

              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CameraOverlayScreen()),
              );
            },
            child: Container(
              width: 14.w,
              height: 4.h,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: Color.fromARGB(153, 52, 1, 52),
                  border: GradientBoxBorder(
                    gradient: LinearGradient(colors: [
                      Color(0xff41035E),
                      Color(0xff003D78),
                      Color(0xff003D78)
                    ]),
                    width: 6.sp,
                  ),
                  borderRadius: BorderRadius.circular(13.sp)),
              child: Text(
                'OK',
                style: GoogleFonts.mulish(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showDirectoryNameDialogSedan() async {
    final textEditingController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
            side: BorderSide(
              color: Color(0xff41035E),
              width: 4.sp,
            ),
            borderRadius: BorderRadius.all(Radius.circular(15.sp))),
        backgroundColor: Color.fromARGB(255, 23, 1, 34),
        title: Center(
          child: Text(
            'Enter Project Name',
            style: GoogleFonts.mulish(
              fontSize: 16.sp,
              fontWeight: FontWeight.w400,
              color: Colors.white,
            ),
          ),
        ),
        content: TextField(
          style: GoogleFonts.mulish(
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
          controller: textEditingController,
          decoration: InputDecoration(
            enabledBorder: UnderlineInputBorder(
                borderSide: BorderSide(
              color: Color.fromARGB(95, 255, 255, 255),
            )),
            focusedBorder: UnderlineInputBorder(
                borderSide: BorderSide(
              color: Color.fromARGB(95, 255, 255, 255),
            )),
            hintText: 'Project Name',
            hintStyle: GoogleFonts.mulish(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              color: const Color.fromARGB(198, 255, 255, 255),
            ),
          ),
        ),
        actions: [
          MaterialButton(
            onPressed: () {
              setState(() {
                _directoryName = textEditingController.text;
              });
              _directoryController.setDirectoryName(textEditingController.text);
              Navigator.pop(context);

              Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => SedanCameraOverlayScreen()),
              );
            },
            child: Container(
              width: 14.w,
              height: 4.h,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: Color.fromARGB(153, 52, 1, 52),
                  border: GradientBoxBorder(
                    gradient: LinearGradient(colors: [
                      Color(0xff41035E),
                      Color(0xff003D78),
                      Color(0xff003D78)
                    ]),
                    width: 6.sp,
                  ),
                  borderRadius: BorderRadius.circular(13.sp)),
              child: Text(
                'OK',
                style: GoogleFonts.mulish(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _updateDirectoriesList() async {
    final directory = Directory(widget.outputPath);
    final directories = directory
        .listSync()
        .whereType<Directory>()
        .map((dir) => dir.path)
        .toList();

    setState(() {
      _directories = directories;
    });
  }


  Future<List<String>> _getDirectories() async {
    final path = '/storage/emulated/0/Download/.FrameExtracted/';
    final directory = Directory(path);
    final directories = directory.listSync().where((e) => e is Directory).map((e) => e.path).toList();
    return directories;
  }

  Future<void> _showAllDirectories() async {
    final directories = await _getDirectories();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AllDirectoriesPage(directories: directories),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    print('getuseruser: ${_getUserName()}');
    return Scaffold(
        appBar: AppBar(
          elevation: 1,
          automaticallyImplyLeading: false,
          backgroundColor: Colors.black,
          title: Padding(
            padding: EdgeInsets.fromLTRB(4.w, 0, 4.w, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 5.w,
                  child: MaterialButton(
                    minWidth: 5.h,
                    padding: EdgeInsets.all(0),
                    onPressed: widget.onMenuPressed,
                    child: Image.asset("assets/menu.png"),
                  ),
                ),
                Center(
                  child: Text(
                    'Modula',
                    style: GoogleFonts.mulish(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                      color: Colors.white,
                    ),
                  ),
                ),
                Center(
                  child: Obx(() {
                    final image = profileController.image.value;
                    if (image != null) {
                      return Container(
                        width: 4.h,
                        height: 4.h,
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
                        radius: 2.h,
                        child: Image.asset("assets/pfp.png"),
                      );
                    }
                  }),
                ),
              ],
            ),
          ),
        ),
        body: Container(
          height: 100.h,
          width: 100.w,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.01, 0.15, 0.9],
              colors: [
                Colors.black,
                Color.fromARGB(255, 65, 3, 94),
                Colors.black,
              ],
            ),
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(8.w, 2.h, 8.w, 0),
            child: ListView(
              // mainAxisAlignment: MainAxisAlignment.start,
              // crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recents',
                      style: GoogleFonts.mulish(
                        fontSize: 19.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                    MaterialButton(
                      onPressed: () => _showAllDirectories(),
                      child: Container(
                        width: 25.w,
                        height: 5.h,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            color: Color.fromARGB(172, 52, 1, 52),
                            border: GradientBoxBorder(
                              gradient: LinearGradient(colors: [
                                Color(0xff41035E),
                                Color(0xff003D78),
                                Color(0xff003D78)
                              ]),
                              width: 5.sp,
                            ),
                            borderRadius: BorderRadius.circular(13.sp)),
                        child: Text(
                          'View All',
                          style: GoogleFonts.mulish(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w400,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 1.5.h),
                Container(
                  height: 30.h,
                  child: ClipRRect(
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(25.sp),
                      bottomRight: Radius.circular(25.sp),
                    ),
                    child: Align(
                      alignment: Alignment.center,
                      child: Swiper(
                          itemWidth: 100
                              .w, // Increase the itemWidth to add larger gaps
                          itemHeight: 40.h, // Adjust this value as needed
                          loop: true,
                          indicatorLayout: PageIndicatorLayout.SCALE,
                          duration: 400,
                          scrollDirection: Axis.horizontal,
                          itemBuilder: (context, index) {
                            return Container(
                              decoration: BoxDecoration(
                                  image: DecorationImage(
                                    fit: BoxFit.cover,
                                    image: AssetImage(imagePath[index]),
                                  ),
                                  borderRadius: BorderRadius.circular(20.sp),
                                  border: Border.all(color: Colors.black)),
                            );
                          },
                          itemCount: imagePath.length,
                          layout: SwiperLayout.TINDER,
                          viewportFraction: 0.8),
                    ),
                  ),
                ),
                SizedBox(
                  height: 2.h,
                ),
                Divider(
                  height: 3.h,
                  color: const Color.fromARGB(151, 255, 255, 255),
                  thickness: 0.5,
                ),
                SizedBox(
                  height: 1.5.h,
                ),
                Text(
                  'Welcome Back',
                  style: GoogleFonts.mulish(
                    fontSize: 21.sp,
                    fontWeight: FontWeight.w300,
                    letterSpacing: 0.5,
                    color: Colors.white,
                  ),
                ),
                SizedBox(
                  height: 0.5.h,
                ),
                Text(_accountName + "!",
                    style: GoogleFonts.mulish(
                      fontSize: 19.sp,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                      color: Colors.white,
                    )),
                SizedBox(
                  height: 2.h,
                ),
                Text(
                    'Step into the world of \nImmersive Car Visuals:\nCapture,Customize,\nand Showcase in 360°',
                    style: GoogleFonts.mulish(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w300,
                      letterSpacing: 0.5,
                      color: Colors.white,
                    )),
                SizedBox(
                  height: 5.h,
                ),
                MaterialButton(
                  onPressed: () {
                    BottomSheet(context);
                  },
                  child: Center(
                    child: Container(
                      width: 63.w,
                      height: 7.5.h,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: Color.fromARGB(116, 52, 1, 52),
                          border: GradientBoxBorder(
                            gradient: LinearGradient(colors: [
                              Color(0xff41035E),
                              Color(0xff003D78),
                              Color(0xff003D78)
                            ]),
                            width: 4.sp,
                          ),
                          borderRadius: BorderRadius.circular(13.sp)),
                      child: Text(
                        'CREATE 3D MODEL',
                        style: GoogleFonts.mulish(
                          fontSize: 17.5.sp,
                          fontWeight: FontWeight.w400,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ));
  }

  Future<dynamic> BottomSheet(BuildContext context) {
    return showModalBottomSheet(
      backgroundColor: Colors.black,
      elevation: 10,
      context: context,
      shape: ContinuousRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(35.sp),
          topRight: Radius.circular(35.sp),
        ),
      ),
      builder: (BuildContext context) {
        return Container(
          height: 33.h,
          alignment: Alignment.center,
          padding: EdgeInsets.all(25.sp),
          decoration: BoxDecoration(
            border: GradientBoxBorder(
              gradient: LinearGradient(colors: [
                Color(0xff41035E),
                Color(0xff003D78),
                Color(0xff003D78)
              ]),
              width: 6.sp,
            ),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(22.sp),
              topRight: Radius.circular(22.sp),
            ),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.1, 0.3, 0.9],
              colors: [
                Colors.black,
                Color.fromARGB(175, 65, 3, 94),
                Colors.black,
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              MaterialButton(
                onPressed: () async {
                  _showDirectoryNameDialogSedan();
                },
                child: Center(
                  child: Container(
                    padding: EdgeInsets.all(18.sp),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Color.fromARGB(153, 52, 1, 52),
                      border: GradientBoxBorder(
                        gradient: LinearGradient(colors: [
                          Color(0xff41035E),
                          Color(0xff003D78),
                          Color(0xff003D78),
                        ]),
                        width: 6.sp,
                      ),
                      borderRadius: BorderRadius.circular(13.sp),
                    ),
                    child: Text(
                      'Sedan',
                      style: GoogleFonts.mulish(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 3.h),
              MaterialButton(
                onPressed: () async {
                  _showDirectoryNameDialogSUV();
                },
                child: Center(
                  child: Container(
                    padding: EdgeInsets.all(18.sp),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: Color.fromARGB(153, 52, 1, 52),
                        border: GradientBoxBorder(
                          gradient: LinearGradient(colors: [
                            Color(0xff41035E),
                            Color(0xff003D78),
                            Color(0xff003D78)
                          ]),
                          width: 6.sp,
                        ),
                        borderRadius: BorderRadius.circular(13.sp)),
                    child: Text(
                      'SUV',
                      style: GoogleFonts.mulish(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 4.h),
              if (_isExtractingFrames)
                Center(
                    child: CircularProgressIndicator(
                  color: Color(0xff41035E),
                )),
            ],
          ),
        );
      },
    );
  }
}
