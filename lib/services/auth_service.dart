import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<String?> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await result.user!.updateDisplayName(name);

      // Auth-State neu laden damit das Auth-Gate reagiert
      await result.user!.reload();

      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          return 'Diese E-Mail wird bereits verwendet.';
        case 'weak-password':
          return 'Das Passwort ist zu schwach (min. 6 Zeichen).';
        case 'invalid-email':
          return 'Ungültige E-Mail Adresse.';
        default:
          return 'Fehler: ${e.code} - ${e.message}';
      }
    } catch (e) {
      return 'Fehler: $e';
    }
  }

  // Sign in
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          return 'Kein Benutzer mit dieser Email-Adresse gefunden.';
        case 'wrong-password':
          return 'Falsches Passwort.';
        case 'invalid-email':
          return 'Die Email-Adresse ist ungültig.';
        case 'user-disabled':
          return 'Dieser Benutzer wurde deaktiviert.';
        default:
          return 'Fehler: ${e.code} - ${e.message}';
      }
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }
}