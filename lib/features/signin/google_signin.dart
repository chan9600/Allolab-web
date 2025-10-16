import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/utils.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleSignin extends StatelessWidget {
  const GoogleSignin({super.key});


      Future<void> signInWithGoogle() async {
  // Trigger the authentication flow
  final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

  // Obtain the auth details from the request
  final GoogleSignInAuthentication? googleAuth = await googleUser?.authentication;

  // Create a new credential
  final credential = GoogleAuthProvider.credential(
    accessToken: googleAuth?.accessToken,
    idToken: googleAuth?.idToken,
  );

  // Once signed in, return the UserCredential
  var d = await FirebaseAuth.instance.signInWithCredential(credential);

  Map<String,dynamic>? userdata = d.additionalUserInfo?.profile;

  print(userdata);


}


  @override
  Widget build(BuildContext context) {
    return                         Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.15),
                                spreadRadius: 0,
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton.icon(
                            onPressed: () {
                              signInWithGoogle();
                            },
                            icon: Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: CachedNetworkImage(
                                imageUrl: 
                                'https://www.google.com/favicon.ico',
                                height: 20,
                                width: 20,
                              ),
                            ),
                            label: Text(
                              "Sign in with Google".tr,
                              style: const TextStyle(
                                color: Colors.black87,
                                fontWeight: FontWeight.w500,
                                fontSize: 15,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                                side: BorderSide(color: Colors.grey[200]!),
                              ),
                              elevation: 0,
                            ),
                          ),
                        );
                        
  }
}