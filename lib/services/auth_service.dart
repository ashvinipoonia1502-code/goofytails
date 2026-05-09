import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  // This gives us access to Firebase Auth
  // Think of it as our connection to Firebase's login system
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // GET CURRENT USER
  // Returns the currently logged in user
  // Returns null if nobody is logged in
  User? get currentUser => _auth.currentUser;

  // STREAM OF AUTH STATE
  // This automatically detects if user logs in or out
  // Stream = like a live feed that keeps watching
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // SIGN UP WITH EMAIL AND PASSWORD
  // Creates a brand new account in Firebase
  Future<String?> signUp({
    required String email,
    required String password,
  }) async {
    try {
      // Try to create account
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      // null means SUCCESS — no error
      return null;
    } on FirebaseAuthException catch (e) {
      // FirebaseAuthException gives us specific error codes
      // We convert them to simple readable messages
      if (e.code == 'weak-password') {
        return 'Password must be at least 6 characters';
      } else if (e.code == 'email-already-in-use') {
        return 'An account already exists with this email';
      } else if (e.code == 'invalid-email') {
        return 'Please enter a valid email address';
      }
      return 'Something went wrong. Please try again.';
    }
  }

  // SIGN IN WITH EMAIL AND PASSWORD
  // Logs in existing user
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      // Try to login
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      // null means SUCCESS
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        return 'No account found with this email';
      } else if (e.code == 'wrong-password') {
        return 'Incorrect password';
      } else if (e.code == 'invalid-email') {
        return 'Please enter a valid email address';
      } else if (e.code == 'invalid-credential') {
        return 'Incorrect email or password';
      }
      return 'Something went wrong. Please try again.';
    }
  }

  // SIGN OUT
  // Logs out the current user from both Firebase and Google
  Future<void> signOut() async {
    try {
      // Sign out from Google (so account picker shows next time)
      await GoogleSignIn.instance.signOut();
    } catch (e) {
      // Ignore Google signout errors (user might not be Google-signed-in)
    }
    // Sign out from Firebase (this triggers main.dart's StreamBuilder)
    await FirebaseAuth.instance.signOut();
  }

  // SIGN IN WITH GOOGLE (v7.2.0 API)
  Future<String?> signInWithGoogle() async {
    try {
      // Step 1: Initialize Google Sign-In
      await GoogleSignIn.instance.initialize();

      // Step 2: Trigger the authentication flow
      final GoogleSignInAccount googleUser = await GoogleSignIn.instance
          .authenticate();

      // Step 3: Get the auth tokens
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      // Step 4: Create Firebase credential
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      // Step 5: Sign in to Firebase
      await _auth.signInWithCredential(credential);

      // null means SUCCESS
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Google sign in failed';
    } catch (e) {
      return 'Google sign in failed. Please try again.';
    }
  }
  // ============================================
  // PHONE NUMBER + OTP LOGIN
  // ============================================

  // STEP 1: SEND OTP TO PHONE NUMBER
  Future<String?> sendOTP({
    required String phoneNumber,
    required Function(String verificationId) onCodeSent,
    required Function(String error) onError,
  }) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        // Auto-detection succeeded — user is already signed in
        // Don't call onCodeSent because no manual code entry needed
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Already handled by Firebase's auth state listener
          // main.dart's StreamBuilder will navigate automatically
        },
        verificationFailed: (FirebaseAuthException e) {
          onError(e.message ?? 'Failed to send OTP');
        },
        codeSent: (String verificationId, int? resendToken) {
          onCodeSent(verificationId);
        },
        codeAutoRetrievalTimeout: (String verificationId) {},
        timeout: const Duration(seconds: 60),
      );
      return null;
    } catch (e) {
      return 'Failed to send OTP. Please try again.';
    }
  }

  // STEP 2: VERIFY THE OTP CODE USER ENTERED
  // verificationId came from sendOTP
  // smsCode is what the user typed
  Future<String?> verifyOTP({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      // Create credential from the OTP
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      // Sign in to Firebase with this credential
      await _auth.signInWithCredential(credential);

      // null means SUCCESS
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-verification-code') {
        return 'Invalid OTP. Please check and try again.';
      } else if (e.code == 'session-expired') {
        return 'OTP expired. Please request a new one.';
      }
      return e.message ?? 'OTP verification failed';
    } catch (e) {
      return 'Verification failed. Please try again.';
    }
  }
}
