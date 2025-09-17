import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:camera/camera.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:get/get.dart';
import 'package:modula/Controller/Controllers.dart';
import 'package:modula/Views/Screens/SUV/Model360.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:gradient_borders/gradient_borders.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class CameraOverlayScreen extends StatefulWidget {
  final outputPath = Get.find<OutputPathController>().outputPath;
  @override
  _CameraOverlayScreenState createState() => _CameraOverlayScreenState();
}

class _CameraOverlayScreenState extends State<CameraOverlayScreen> {
  late CameraController _controller;
  Future<void>? _initializeControllerFuture;
  bool _showOverlay = true;
  int _currentFrameIndex = 0;
  bool _isSaving = false;
  bool _isExtractingFrames = false;
  final DirectoryController _directoryController =
      Get.find<DirectoryController>();
  List<String> frameNames = [
    '1.jpg',
    '2.jpg',
    '3.jpg',
    '4.jpg',
    '5.jpg',
    '6.jpg',
    '7.jpg',
    '8.jpg',
    '9.jpg',
    '10.jpg',
    '11.jpg',
    '12.jpg',
    '13.jpg',
    '14.jpg',
    '15.jpg',
    '16.jpg',
    '17.jpg',
    '18.jpg',
    '19.jpg',
    '20.jpg',
    '21.jpg',
    '22.jpg',
    '23.jpg',
  ];
  List<String> frames = [
    'frame1.png',
    'frame2.png',
    'frame3.png',
    'frame4.png',
    'frame5.png',
    'frame6.png',
    'frame7.png',
    'frame8.png',
    'frame9.png',
    'frame10.png',
    'frame11.png',
    'frame12.png',
    'frame13.png',
    'frame14.png',
    'frame15.png',
    'frame16.png',
    'frame17.png',
    'frame18.png',
    'frame19.png',
    'frame20.png',
    'frame21.png',
    'frame22.png',
    'frame23.png',
  ];
  final ImagePicker _imagePicker = ImagePicker();
  List<File?> _selectedImages = List.generate(11, (_) => null);
  final ProfileController profileController = Get.put(ProfileController());

  @override
  void initState() {
    super.initState();
    WidgetsFlutterBinding.ensureInitialized();
    availableCameras().then((cameras) {
      final camera = cameras.first;
      _controller = CameraController(
        camera,
        ResolutionPreset.medium,
      );
      _initializeControllerFuture = _controller.initialize();
      setState(() {
        _showOverlay = true;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _saveCurrentFrame() async {
    try {
      setState(() {
        _isSaving = true;
      });

      await _initializeControllerFuture;
      final image = await _controller.takePicture();

      final outputPath = Get.find<OutputPathController>().outputPath;

      final finalPath =
          '$outputPath${_directoryController.directoryName.value}/';

      // Create the directory if it doesn't exist
      final Directory directory = Directory(finalPath);
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      final imageName = frameNames[_currentFrameIndex];
      final imagePath = '$finalPath$imageName';
      final File newImage = await File(image.path).copy(imagePath);

      await ImageGallerySaver.saveFile(newImage.path);

      setState(() {
        _isSaving = false;
        _currentFrameIndex++; // Move to the next frame
        if (_currentFrameIndex >= frameNames.length) {
          _currentFrameIndex = 0;
          _generate_interior();
        }
      });

      print('Image saved successfully in $imagePath');
    } catch (e) {
      setState(() {
        _isSaving = false;
      });

      print('Error while saving image: $e');
    }
  }

//interior//
  Future<void> _generate_interior() async {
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
        title: Text(
          'Do you want to generate interior?',
          style: GoogleFonts.mulish(
            fontSize: 16.sp,
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
        ),
        actions: [
          MaterialButton(
            minWidth: 10.w,
            padding: EdgeInsets.all(0),
            onPressed: () async {
              Navigator.pop(context);
              _showImageSourceDialog();
            },
            child: Container(
              width: 16.w,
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
                'Yes',
                style: GoogleFonts.mulish(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          MaterialButton(
            minWidth: 10.w,
            onPressed: () {
              Navigator.pop(context);
              _generate_parts();
            },
            child: Container(
              width: 16.w,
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
                'Skip',
                style: GoogleFonts.mulish(
                  fontSize: 13.sp,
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

  Future<void> _showImageSourceDialog() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.sp),
        ),
        backgroundColor: Color.fromARGB(255, 23, 1, 34),
        title: Text(
          'Select Image Source',
          style: GoogleFonts.mulish(
            fontSize: 16.sp,
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MaterialButton(
              onPressed: () async {
                Navigator.pop(context); // Close the dialog
                await _captureInteriorImage(ImageSource.camera);
              },
              child: Center(
                child: Container(
                  width: 50.w,
                  height: 5.h,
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
                    'Capture From Camera',
                    style: GoogleFonts.mulish(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w400,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 1.h),
            MaterialButton(
              onPressed: () async {
                Navigator.pop(context); // Close the dialog
                await _captureInteriorImage(ImageSource.gallery);
              },
              child: Center(
                child: Container(
                  width: 50.w,
                  height: 5.h,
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
                    'Select From Gallery',
                    style: GoogleFonts.mulish(
                      fontSize: 15.sp,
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
    );
  }

  Future<void> _captureInteriorImage(ImageSource source) async {
    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile != null) {
      final outputPath =
          '${widget.outputPath}/${_directoryController.directoryName.value}/';
      final interiorPath = '$outputPath/interior.jpg';
      final File capturedImage = File(pickedFile.path);
      await capturedImage.copy(interiorPath);

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.sp),
          ),
          backgroundColor: Color.fromARGB(255, 23, 1, 34),
          title: Text(
            'Image Saved Successfully',
            style: GoogleFonts.mulish(
              fontSize: 16.sp,
              fontWeight: FontWeight.w400,
              color: Colors.white,
            ),
          ),
          content: Text(
            'Do you want to proceed?',
            style: GoogleFonts.mulish(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              color: Color.fromARGB(154, 255, 255, 255),
            ),
          ),
          actions: [
            MaterialButton(
              onPressed: () {
                Navigator.pop(context); // Close the success dialog
                _generate_parts();
              },
              child: Container(
                width: 17.w,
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
                  borderRadius: BorderRadius.circular(13.sp),
                ),
                child: Text(
                  'Proceed',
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
  }

//parts//

  Future<void> _generate_parts() async {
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
        title: Text(
          'Do you want to generate parts?',
          style: GoogleFonts.mulish(
            fontSize: 16.sp,
            fontWeight: FontWeight.w400,
            color: Colors.white,
          ),
        ),
        actions: [
          MaterialButton(
            minWidth: 10.w,
            padding: EdgeInsets.all(0),
            onPressed: () async {
              Navigator.pop(context);
              _interior_pictures();
            },
            child: Container(
              width: 16.w,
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
                'Yes',
                style: GoogleFonts.mulish(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          MaterialButton(
            minWidth: 10.w,
            onPressed: () {
              _showImageCaptureDialog();
            },
            child: Container(
              width: 16.w,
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
                'Skip',
                style: GoogleFonts.mulish(
                  fontSize: 13.sp,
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

  Future<void> _getImage(int index, ImageSource source) async {
    final pickedImage = await _imagePicker.pickImage(source: source);
    if (pickedImage != null) {
      final carPartName = getCarPartName(index);
      final fileName = '$carPartName.jpg';
      final outputPath =
          '${widget.outputPath}/${_directoryController.directoryName.value}/';

      final selectedImage = File(pickedImage.path);
      final savedImage = await selectedImage.copy('$outputPath/$fileName');

      setState(() {
        _selectedImages[index] = savedImage;
      });
    }
  }

  Future<void> _interior_pictures() async {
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
            'Choose Pictures',
            style: GoogleFonts.mulish(
              fontSize: 16.sp,
              fontWeight: FontWeight.w400,
              color: Colors.white,
            ),
          ),
        ),
        content: StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Container(
              width: 95.w,
              child: ListView.builder(
                itemCount: 11,
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  bool isSelected = _selectedImages[index] != null;

                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 16.sp,
                        backgroundColor: Color.fromARGB(255, 70, 14, 80),
                        backgroundImage: isSelected
                            ? FileImage(_selectedImages[index]!)
                            : null,
                        child:
                            isSelected ? null : Icon(Icons.image, size: 16.sp),
                      ),
                      SizedBox(width: 3.w),
                      Text(
                        getCarPartName(index),
                        style: GoogleFonts.mulish(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w400,
                          color: Colors.white,
                        ),
                      ),
                      Spacer(),
                      if (isSelected)
                        Icon(
                          Icons.check_circle,
                          size: 16.sp,
                          color: Colors.green,
                        ),
                      IconButton(
                        padding: EdgeInsets.all(0),
                        icon: Icon(
                          Icons.photo_library,
                          size: 17.sp,
                          color: Colors.white,
                        ),
                        onPressed: () async {
                          await _getImage(index, ImageSource.gallery);
                          setState(() {}); // Update UI after selecting image
                        },
                      ),
                      IconButton(
                        padding: EdgeInsets.all(0),
                        icon: Icon(
                          Icons.camera_alt,
                          size: 17.sp,
                          color: Colors.white,
                        ),
                        onPressed: () async {
                          await _getImage(index, ImageSource.camera);
                          setState(() {}); // Update UI after selecting image
                        },
                      ),
                    ],
                  );
                },
              ),
            );
          },
        ),
        actions: [
          MaterialButton(
            minWidth: 10.w,
            padding: EdgeInsets.all(0),
            onPressed: () async {
              Navigator.pop(context);
              setState(() {
                _selectedImages = List.generate(8, (_) => null);
              });
              _showImageCaptureDialog();
            },
            child: Container(
              width: 16.w,
              height: 4.h,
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
                'Proceed',
                style: GoogleFonts.mulish(
                  fontSize: 13.sp,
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

//parts//
  void _showImageCaptureDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Image Capture Completed"),
        content: Text("Choose an option:"),
        actions: [
          TextButton(
            onPressed: () async {
              // Handle "With Background Removal" action here
              Navigator.of(context).pop();

              // Call _processImages with the captured frames
              List<File> capturedFrames = [];
              for (String frameName in frameNames) {
                final finalPath =
                    '${Get.find<OutputPathController>().outputPath}${_directoryController.directoryName}/$frameName';
                final File frame = File(finalPath);
                capturedFrames.add(frame);
              }

              // Process the captured frames for background removal
              await _processImages(capturedFrames);

              // Navigate to the 360-degree view page with the directory path
              final outputPath = Get.find<OutputPathController>().outputPath;
              final finalPath =
                  '$outputPath${_directoryController.directoryName}/';

              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => Complete360ViewPage(
                    directoryPath: finalPath,
                  ),
                ),
              );
            },
            child: Text("With Background Removal"),
          ),
          TextButton(
            onPressed: () {
              // Handle "Without Background Removal" action here
              Navigator.of(context).pop();

              // Modify this section to open the 360-degree view page
              final outputPath = Get.find<OutputPathController>().outputPath;
              final finalPath =
                  '$outputPath${_directoryController.directoryName}/';

              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => Complete360ViewPage(
                    directoryPath: finalPath,
                  ),
                ),
              );
            },
            child: Text("Without Background Removal"),
          ),
        ],
      ),
    );
  }

  Future<void> _processImages(List<File> images) async {
    for (int i = 0; i < images.length; i++) {
      File selectedImage = images[i];

      setState(() {
        _isExtractingFrames = true; // Show CircularProgressIndicator
      });

      final url =
          "https://remove-background-image2.p.rapidapi.com/remove-background";
      final headers = {
        "X-RapidAPI-Key": "81155407b8msh52748ada5fa659dp122257jsne4d9decc4036",
        "X-RapidAPI-Host": "remove-background-image2.p.rapidapi.com"
      };

      var request = http.MultipartRequest('POST', Uri.parse(url));
      request.headers.addAll(headers);
      var file = await http.MultipartFile.fromPath('file', selectedImage.path);
      request.files.add(file);

      var response = await request.send();
      if (response.statusCode == 200) {
        var responseData = await response.stream.toBytes();
        var responseString = utf8.decode(responseData);
        var data = json.decode(responseString);
        var status = data['status'];

        if (status) {
          var image = data['image'];
          var imageBytes = base64.decode(image);
          await selectedImage.writeAsBytes(imageBytes);
        }
      } else {
        print('Request failed with status: ${response.statusCode}');
      }

      setState(() {
        _isExtractingFrames = false; // Hide CircularProgressIndicator
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
            stops: [0, 0.1, 0.85, 1.5],
            colors: [
              Color.fromARGB(255, 0, 0, 0),
              Color.fromARGB(255, 65, 3, 94),
              Color.fromARGB(255, 65, 3, 94),
              Colors.black,
            ],
          ),
        ),
        child:  FutureBuilder<void>(
            future: _initializeControllerFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                return Stack(
                  children: [
                    Container(
                      height: 100.h,
                      width: 100.w,
                    ),
                    Center(child: CameraPreview(_controller)),
                    if (_showOverlay)
                      Center(
                        child: Image.asset(
                          'assets/${frames[_currentFrameIndex]}',
                          height: 38.h,
                          color: Colors.white,
                        ),
                      ),
                  ],
                );
              } else {
                return Center(child: CircularProgressIndicator());
              }
            },
          ),

        // FutureBuilder<void>(
        //   future: _initializeControllerFuture,
        //   builder: (context, snapshot) {
        //     if (snapshot.connectionState == ConnectionState.done) {
        //       return Stack(
        //         children: [
        //           Container(
        //             height: 100.h,
        //             width: 100.w,
        //           ),
        //           Center(child: CameraPreview(_controller)),
        //           if (_showOverlay)
        //             Center(
        //               child: Image.asset(
        //                 'assets/${frames[_currentFrameIndex]}',
        //                 height: 38.h,
        //                 color: Colors.white,
        //               ),
        //             ),
        //         ],
        //       );
        //     } else {
        //       return Center(child: CircularProgressIndicator());
        //     }
        //   },
        // ),
      ),
      floatingActionButton: Padding(
        padding: EdgeInsets.all(20.sp),
        child: FloatingActionButton(
          backgroundColor: Color.fromARGB(255, 65, 3, 94),
          onPressed: _isSaving ? null : _saveCurrentFrame,
          child: _isSaving
              ? CircularProgressIndicator(
                  color: Colors.white,
                )
              : Icon(
                  Icons.camera,
                  size: 30.sp,
                ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  String getCarPartName(int index) {
    switch (index) {
      case 0:
        return 'Bumper';
      case 1:
        return 'Bonnet';
      case 2:
        return 'Right Head Light';
      case 3:
        return 'Left Head Light';
      case 4:
        return 'Front Tyre Left';
      case 5:
        return 'Front Tyre Right';
      case 6:
        return 'Back Tyre Left';
      case 7:
        return 'Back Tyre Right';
      case 8:
        return 'Left Tail Light';
      case 9:
        return 'Right Tail Light';
      case 10:
        return 'Trunk';
      default:
        return '';
    }
  }
}
