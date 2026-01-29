import 'package:firebase_auth/firebase_auth.dart';
import 'error_service.dart';
import 'firestore_service.dart';

class AuthService {
  FirebaseAuth? get _auth {
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  Stream<User?> get authStateChanges => _auth?.authStateChanges() ?? Stream.value(null);
  User? get currentUser => _auth?.currentUser;

  Future<UserCredential?> signIn(String email, String password) async {
    try {
      final auth = _auth;
      if (auth == null) throw Exception('Firebase not initialized');
      return await auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      ErrorService.show(e.message ?? 'Login failed');
      return null;
    } catch (e) {
      ErrorService.handle(e, context: 'SignIn');
      return null;
    }
  }

  Future<UserCredential?> signInAnonymously() async {
    try {
      final auth = _auth;
      if (auth == null) throw Exception('Firebase not initialized');
      return await auth.signInAnonymously();
    } on FirebaseAuthException catch (e) {
      ErrorService.show(e.message ?? 'Guest login failed');
      return null;
    } catch (e) {
      ErrorService.handle(e, context: 'GuestLogin');
      return null;
    }
  }

  Future<UserCredential?> register(String email, String password) async {
    try {
      final auth = _auth;
      if (auth == null) throw Exception('Firebase not initialized');
      return await auth.createUserWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      ErrorService.show(e.message ?? 'Registration failed');
      return null;
    } catch (e) {
      ErrorService.handle(e, context: 'Register');
      return null;
    }
  }

  Future<void> signOut() async {
    try {
      await _auth?.signOut();
    } catch (e) {
      ErrorService.handle(e, context: 'SignOut');
    }
  }

  Future<void> deleteAccount() async {
    try {
      final user = _auth?.currentUser;
      if (user == null) return;

      // 1. Delete Firestore Data first
      final firestore = FirestoreService();
      await firestore.deleteUserData(user.uid);

      // 2. Delete Auth Account
      await user.delete();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        ErrorService.show('Please log out and log back in before deleting your account for security.');
      } else {
        ErrorService.show(e.message ?? 'Account deletion failed');
      }
      rethrow;
    } catch (e) {
      ErrorService.handle(e, context: 'DeleteAccount');
      rethrow;
    }
  }
}

