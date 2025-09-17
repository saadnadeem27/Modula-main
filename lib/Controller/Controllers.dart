import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class OutputPathController extends GetxController {
  final String outputPath;
  String directoryName = '';
  OutputPathController(this.outputPath);
}




class ProfileController extends GetxController {
  Rx<XFile?> image = Rx<XFile?>(null);
  RxString profileImagePath = RxString('assets/pfp.png');
  RxString googleUserName = ''.obs;

  void setImage(XFile? file) {
    image.value = file;
    profileImagePath.value = file?.path ?? 'assets/pfp.png';
  }

  void setUserName(String val) {
    googleUserName.value = val;
  }
}

class DirectoryController extends GetxController {
  RxString directoryName = ''.obs;
  var backgroundRemovalEnabled = false.obs;

  void setDirectoryName(String name) {
    directoryName.value = name;
  }

  void setBackgroundRemovalStatus(bool enabled) {
    backgroundRemovalEnabled.value = enabled;
  }
}
