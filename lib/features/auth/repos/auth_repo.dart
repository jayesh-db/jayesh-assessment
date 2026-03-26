import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import '../../../services/firebase_service.dart';

class AuthRepo {
  final FirebaseService _firebase = Get.put(FirebaseService());

  Future<UserCredential> registerWithEmailPassword(
    String email,
    String password,
  ) async {
    return await _firebase.auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential> loginWithEmailPassword(
    String email,
    String password,
  ) async {
    return await _firebase.auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> saveUserData(
    String uid,
    String name,
    String phone,
    String email,
  ) async {
    print("Saving user data: $uid, $name, $phone, $email");
    await _firebase.firestore.collection('users').doc(uid).set({
      'name': name,
      'phone': phone,
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> loginWithPhone({
    required String phoneNumber,
    required Function(String, int?) codeSent,
    required Function(FirebaseAuthException) verificationFailed,
  }) async {
    print("Logging in with Phone Number: $phoneNumber");
    await _firebase.auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (PhoneAuthCredential credential) {},
      verificationFailed: verificationFailed,
      codeSent: codeSent,
      codeAutoRetrievalTimeout: (String verificationId) {},
    );
  }

  Future<UserCredential> verifyOTP(
    String verificationId,
    String smsCode,
  ) async {
    PhoneAuthCredential credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    return await _firebase.auth.signInWithCredential(credential);
  }

  Future<Map<String, dynamic>?> getUserData(String uid) async {
    final doc = await _firebase.firestore.collection('users').doc(uid).get();
    return doc.data();
  }

  Future<void> logout() async {
    await _firebase.auth.signOut();
  }
}
