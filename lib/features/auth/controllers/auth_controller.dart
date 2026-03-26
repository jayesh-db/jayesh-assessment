import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';

import '../repos/auth_repo.dart';
import '../../../services/storage_service.dart';

class AuthController extends GetxController {
  final AuthRepo _authRepo = AuthRepo();
  final StorageService _storageService = Get.find<StorageService>();

  var isLoading = false.obs;
  var verificationId = ''.obs;
  var userProfile = RxMap<String, dynamic>({});

  Future<void> fetchUserData() async {
    print('checking if we got a user session...');
    final uid = _storageService.getSession();
    if (uid != null) {
      print('found uid in storage: $uid. fetching profile...');
      final data = await _authRepo.getUserData(uid);
      if (data != null) {
        userProfile.value = data;
        print('profile loaded!');
      } else {
        print('no profile data found for this uid.');
      }
    } else {
      print('no active session found.');
    }
  }

  Future<void> registerUser({
    required String name,
    required String phone,
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    try {
      print('starting registration for $email');
      isLoading.value = true;
      UserCredential userCred = await _authRepo.registerWithEmailPassword(
        email,
        password,
      );

      if (userCred.user != null) {
        print('user created in auth! saving extra details to firestore...');
        await _authRepo.saveUserData(userCred.user!.uid, name, phone, email);
        await _storageService.saveSession(userCred.user!.uid);
        print('all good, heading to home screen.');
        if (context.mounted) {
          context.go('/home');
        }
      }
    } on FirebaseAuthException catch (e) {
      print('firebase auth threw an error: ${e.code}');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Registration Error: ${e.message ?? "Failed to register"}')));
      }
    } catch (e) {
      print('something went wrong during signup: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loginWithEmail({
    required String email,
    required String password,
    required BuildContext context,
  }) async {
    try {
      print('trying to log in with email: $email');
      isLoading.value = true;
      UserCredential userCred = await _authRepo.loginWithEmailPassword(
        email,
        password,
      );

      if (userCred.user != null) {
        print('login success! saving session token.');
        await _storageService.saveSession(userCred.user!.uid);
        if (context.mounted) {
          context.go('/home');
        }
      }
    } on FirebaseAuthException catch (e) {
      print('auth error on login: ${e.message}');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Login Error: ${e.message ?? "Failed to login"}')));
      }
    } catch (e) {
      print('crash during email login: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loginWithPhone(String phoneNumber, BuildContext context) async {
    try {
      print('starting phone auth for $phoneNumber');
      isLoading.value = true;
      await _authRepo.loginWithPhone(
        phoneNumber: phoneNumber,
        codeSent: (String verId, int? resendToken) {
          print('otp sent out! saving verification id');
          verificationId.value = verId;
          isLoading.value = false;
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Success: OTP code sent to $phoneNumber')));
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          print('phone verification totally failed: ${e.message}');
          isLoading.value = false;
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Verification Failed: ${e.message ?? "Unknown error"}')));
          }
        },
      );
    } catch (e) {
      print('error hooking up phone auth: $e');
      isLoading.value = false;
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> verifyOTP(String smsCode, BuildContext context) async {
    try {
      print('verifying otp now...');
      isLoading.value = true;
      UserCredential userCred = await _authRepo.verifyOTP(
        verificationId.value,
        smsCode,
      );

      if (userCred.user != null) {
        print('otp verified! saving session for uid: ${userCred.user!.uid}');
        await _storageService.saveSession(userCred.user!.uid);
        if (context.mounted) {
          context.go('/home');
        }
      }
    } on FirebaseAuthException catch (e) {
      print('wrong otp or firebase mad at us: ${e.message}');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: Invalid OTP: ${e.message}')));
      }
    } catch (e) {
      print('failed verifying otp: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout(BuildContext context) async {
    try {
      print('user clicked logout, clearing everything');
      isLoading.value = true;
      await _authRepo.logout();
      await _storageService.removeSession();
      print('all cleared, headed back to login');
      if (context.mounted) {
        context.go('/login');
      }
    } catch (e) {
      print('logout crashed for some reason: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: Failed to logout: $e')));
      }
    } finally {
      isLoading.value = false;
    }
  }
}
