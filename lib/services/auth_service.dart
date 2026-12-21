import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth auth = FirebaseAuth.instance;
  Future<UserCredential> login(String email, String password) => auth.signInWithEmailAndPassword(email: email.trim(), password: password);
  Future<UserCredential> signup(String email, String password) => auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
  Future<UserCredential> google() => auth.signInWithProvider(GoogleAuthProvider());
  Future<void> logout() => auth.signOut();
  Future<void> reset(String email) => auth.sendPasswordResetEmail(email: email.trim());
  Future<void> sendOtp(String phone, {required void Function(PhoneAuthCredential) completed, required void Function(FirebaseAuthException) failed, required void Function(String, int?) sent}) => auth.verifyPhoneNumber(phoneNumber: '+92${phone.trim().substring(1)}', verificationCompleted: completed, verificationFailed: failed, codeSent: sent, codeAutoRetrievalTimeout: (_) {});
  Future<UserCredential> verify(String id, String code) => auth.signInWithCredential(PhoneAuthProvider.credential(verificationId: id, smsCode: code.trim()));
  String error(Object e) => e is FirebaseAuthException ? (e.message ?? e.code) : 'Something went wrong. Please try again.';
}
