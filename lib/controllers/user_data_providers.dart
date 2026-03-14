import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:scanalyze/model/user_model.dart';


class UserDataProvider with ChangeNotifier {

  UserModel? _user;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  UserModel? get user => _user;

  GoogleSignIn googleSignIn = GoogleSignIn();

  Future<void> addUserToFirestore(UserModel user) async {
    try {
      if (_auth.currentUser != null) {
        print("Current UID: ${_auth.currentUser?.uid}");
        await _firestore.collection('users').doc(_auth.currentUser!.uid).set(user.toFirestore());
        _user = user;
        print("User added to Firestore");
        notifyListeners();
      }
    } catch (e) {
      print("Error adding user: $e");
    }
  }

  Future<bool> checkUserExists(String email) async {
    try {
      QuerySnapshot querySnapshot = await _firestore.collection('users')
          .where('email', isEqualTo: email)
          .get();
      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      print("Error checking user existence: $e");
      return false;
    }
  }

  Future<void> fetchUserDataByEmail(String email) async {
    try {
      QuerySnapshot query = await _firestore.collection('users').where('email', isEqualTo: email).get();
      if (query.docs.isNotEmpty) {
        _user = UserModel.fromFirestore(query.docs.first);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error fetching user by email: $e");
    }
    notifyListeners();

  }

  Future<void> updateUserProfile(Map<String, dynamic> updatedData) async {
    try {
      if (_auth.currentUser != null) {
        await _firestore.collection('users').doc(_auth.currentUser!.uid).update(updatedData);
        await fetchUserDataByEmail(_auth.currentUser!.email!); // Refresh data
      }
    } catch (e) {
      debugPrint("Error updating user: $e");
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await googleSignIn.signOut();
    _user = null;
    notifyListeners();
  }

}

