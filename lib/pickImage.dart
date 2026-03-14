import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class ImagePickerService {

  File? image;

  final ImagePicker _picker = ImagePicker();

  /// Picks an image from the device's gallery.
  ///
  /// Returns a [File] object representing the selected image, or null if no
  /// image was selected.
  Future<File?> pickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.gallery,
      );

      if (pickedFile != null) {
        print('image path is ${pickedFile.path}');

        image = File(pickedFile.path);

        return image;
      } else {
        // User canceled the picker.
        return null;
      }
    } catch (e) {
      // Handle any errors that occur during image picking.
      print('Error picking image: $e');
      return null;
    }
  }
  Future<File?> clickImage() async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: ImageSource.camera,
      );

      if (pickedFile != null) {
        return File(pickedFile.path);
      } else {
        // User canceled the picker.
        return null;
      }
    } catch (e) {
      // Handle any errors that occur during image picking.
      print('Error picking image: $e');
      return null;
    }
  }
}

requestPermissions()async{
  if(await Permission.camera.request().isDenied){
    Permission.camera.request();
  }
  else{
    return;
  }
}