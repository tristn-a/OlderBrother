import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static bool _googleInitialized = false;

  static Future<void> _saveSocialUserIfNew(User user) async {
    final docRef = _firestore.collection('users').doc(user.uid);
    final doc = await docRef.get();
    if (doc.exists) return;

    final email = user.email ?? '';
    final sanitizedPrefix = email.contains('@')
        ? email.split('@')[0].toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '')
        : '';
    final baseUsername = sanitizedPrefix.isNotEmpty
        ? sanitizedPrefix
        : 'user_${user.uid.substring(0, 6)}';

    await docRef.set({
      'fullName': user.displayName ?? '',
      'username': baseUsername,
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<UserCredential> _signInWithSocialCredential(
    AuthCredential credential,
  ) async {
    final userCredential = await _auth.signInWithCredential(credential);
    if (userCredential.user != null) {
      await _saveSocialUserIfNew(userCredential.user!);
    }
    return userCredential;
  }

  static Future<UserCredential?> signInWithGoogle() async {
    if (!_googleInitialized) {
      await GoogleSignIn.instance.initialize();
      _googleInitialized = true;
    }

    final GoogleSignInAccount googleUser = await GoogleSignIn.instance
        .authenticate();
    final GoogleSignInAuthentication googleAuth = googleUser.authentication;

    final AuthCredential credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
    );
    return _signInWithSocialCredential(credential);
  }

  static Future<UserCredential?> signInWithFacebook() async {
    final LoginResult result = await FacebookAuth.instance.login();
    if (result.status != LoginStatus.success || result.accessToken == null) {
      return null;
    }

    final OAuthCredential credential = FacebookAuthProvider.credential(
      result.accessToken!.tokenString,
    );
    return _signInWithSocialCredential(credential);
  }
}
