import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class UserProfileController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  // Get current user data
  Future<Map<String, dynamic>> getCurrentUserData() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        DocumentSnapshot userDoc = await _firestore
            .collection('buyers')
            .doc(user.uid)
            .get();

        if (userDoc.exists) {
          return userDoc.data() as Map<String, dynamic>;
        } else {
          // Return basic Firebase Auth data if Firestore doc doesn't exist
          return {
            'fullName': user.displayName ?? '',
            'email': user.email ?? '',
            'profileImage': user.photoURL ?? '',
            'phone': '',
            'locality': '',
            'city': '',
            'state': '',
            'pincode': '',
          };
        }
      }
      return {};
    } catch (e) {
      print('Error getting user data: $e');
      return {};
    }
  }

  // Update user profile
  Future<String> updateUserProfile({
    required String fullName,
    required String phone,
    required String address,
    File? profileImage,
  }) async {
    try {
      User? user = _auth.currentUser;
      if (user == null) return 'User not logged in';

      Map<String, dynamic> updateData = {
        'fullName': fullName,
        'phone': phone,
        'locality': address,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Upload profile image if provided
      if (profileImage != null) {
        String imageUrl = await _uploadProfileImage(profileImage, user.uid);
        updateData['profileImage'] = imageUrl;

        // Update Firebase Auth profile
        await user.updatePhotoURL(imageUrl);
      }

      // Update Firebase Auth display name
      await user.updateDisplayName(fullName);

      // Update Firestore document
      await _firestore
          .collection('buyers')
          .doc(user.uid)
          .set(updateData, SetOptions(merge: true));

      return 'success';
    } catch (e) {
      print('Error updating profile: $e');
      return 'Failed to update profile: ${e.toString()}';
    }
  }

  // Upload profile image to Firebase Storage
  Future<String> _uploadProfileImage(File image, String userId) async {
    try {
      Reference ref = _storage
          .ref()
          .child('profile_images')
          .child('$userId.jpg');

      UploadTask uploadTask = ref.putFile(image);
      TaskSnapshot snapshot = await uploadTask;
      String downloadUrl = await snapshot.ref.getDownloadURL();

      return downloadUrl;
    } catch (e) {
      print('Error uploading image: $e');
      throw e;
    }
  }

  // Pick image from camera or gallery
  Future<File?> pickImage({required ImageSource source}) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (pickedFile != null) {
        return File(pickedFile.path);
      }
      return null;
    } catch (e) {
      print('Error picking image: $e');
      return null;
    }
  }
}
