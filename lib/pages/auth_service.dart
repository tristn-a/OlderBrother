import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> _saveSocialUserIfNew(User user) async {
    final docRef = _firestore.collection('users').doc(user.uid);
    final doc = await docRef.get();
    if (!doc.exists) {
      final email = user.email ?? '';
      final baseUsername = email.contains('@')
        ? email.split('@')[0].toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '')
        : 'user_${user.uid.substring(0, 6)}';

      await docRef.set({
        'fullName': user.displayName ?? '',
        'username': baseUsername,
        'email': email,
        "createdAt": FieldValue.serverTimestamp(),
      });
  }
}

//google log in
static Future<UserCredential?> signInWithGoogle() async {
  await GoogleSignIn.instance.initialize();
  final GoogleSignInAccount googleUser = await GoogleSignIn.instance.authenticate();

  final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
  final AuthCredential credential = GoogleAuthProvider.credential(
    idToken: googleAuth.idToken,
  );

  final userCredential = await _auth.signInWithCredential(credential);
  if (userCredential.user != null) {
    await _saveSocialUserIfNew(userCredential.user!);
  }
  return userCredential;
}

//facebook log in
static Future<UserCredential?> signInWithFacebook() async {
  final LoginResult result = await FacebookAuth.instance.login();
  if (result.status == LoginStatus.success && result.accessToken != null) {
    final OAuthCredential credential = FacebookAuthProvider.credential(result.accessToken!.tokenString,);
    final userCredential = await _auth.signInWithCredential(credential);
    if (userCredential.user != null) {
      await _saveSocialUserIfNew(userCredential.user!);
    }
    return userCredential;
  }
  return null;
}
}