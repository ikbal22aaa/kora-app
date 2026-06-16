import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';

enum AuthStatus { uninitialized, authenticated, unauthenticated, loading }

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AuthStatus _status = AuthStatus.uninitialized;
  UserModel? _currentUser;
  String? _errorMessage;

  AuthStatus get status => _status;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.userType == 'admin';
  bool get isJoueur => _currentUser?.userType == 'joueur';
  bool get isEntraineur => _currentUser?.userType == 'entraineur';
  bool get isClub => _currentUser?.userType == 'club';

  AuthService() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    if (firebaseUser == null) {
      _status = AuthStatus.unauthenticated;
      _currentUser = null;
      notifyListeners();
      return;
    }
    _status = AuthStatus.loading;
    notifyListeners();
    await _loadUser(firebaseUser.uid);
  }

  Future<void> _loadUser(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        data['id'] = uid;
        _currentUser = UserModel.fromMap(data);
        _status = AuthStatus.authenticated;
      } else {
        await _auth.signOut();
        _status = AuthStatus.unauthenticated;
        _currentUser = null;
      }
    } catch (e) {
      debugPrint('Error loading user: $e');
      _status = AuthStatus.unauthenticated;
      _currentUser = null;
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _errorMessage = null;
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('Login error: ${e.code} - ${e.message}');
      switch (e.code) {
        case 'user-not-found':
          _errorMessage = 'Aucun compte trouvé avec cet email';
          break;
        case 'wrong-password':
        case 'invalid-credential':
          _errorMessage = 'Email ou mot de passe incorrect';
          break;
        case 'invalid-email':
          _errorMessage = "Format d'email invalide";
          break;
        case 'user-disabled':
          _errorMessage = 'Ce compte a été désactivé';
          break;
        case 'too-many-requests':
          _errorMessage = 'Trop de tentatives. Réessayez plus tard';
          break;
        default:
          _errorMessage = 'Erreur de connexion: ${e.message}';
      }
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint('Login unexpected error: $e');
      _errorMessage = 'Erreur réseau. Vérifiez votre connexion';
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String nom,
    required String email,
    required String password,
    required String userType,
  }) async {
    _errorMessage = null;
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = result.user!.uid;

      final userData = {
        'nom': nom,
        'email': email.trim(),
        'user_type': userType,
        'status': 'pending',
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      };
      await _firestore.collection('users').doc(uid).set(userData);

      final profileData = <String, dynamic>{
        'user_id': uid,
        'rating': 0.0,
      };
      if (userType == 'joueur') {
        profileData.addAll({
          'age': null, 'position': null, 'objectif': null,
          'wilaya': null, 'niveau': null, 'taille': null, 'poids': null,
          'pied_fort': null, 'video_url': null, 'description': null,
        });
        await _firestore.collection('joueurs').doc(uid).set(profileData);
      } else if (userType == 'entraineur') {
        profileData.addAll({
          'nationalite': null, 'langues': null, 'experience': null,
          'anciens_clubs': null, 'specialite': null, 'diplomes': null,
        });
        await _firestore.collection('entraineurs').doc(uid).set(profileData);
      } else if (userType == 'club') {
        profileData.addAll({
          'nom_club': nom, 'ville': null, 'wilaya': null, 'niveau': null,
          'description': null, 'logo_url': null, 'site_web': null,
          'telephone': null, 'email': email.trim(),
        });
        await _firestore.collection('clubs').doc(uid).set(profileData);
      }

      await _loadUser(uid);
      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('Register error: ${e.code} - ${e.message}');
      switch (e.code) {
        case 'email-already-in-use':
          _errorMessage = 'Cette adresse email est déjà utilisée';
          break;
        case 'invalid-email':
          _errorMessage = "Format d'email invalide";
          break;
        case 'weak-password':
          _errorMessage = 'Le mot de passe est trop faible (minimum 6 caractères)';
          break;
        case 'operation-not-allowed':
          _errorMessage = "L'inscription est temporairement désactivée";
          break;
        default:
          _errorMessage = "Erreur d'inscription: ${e.message}";
      }
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint('Register unexpected error: $e');
      _errorMessage = 'Erreur réseau. Vérifiez votre connexion';
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  Future<void> refreshUser() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser != null) {
      await _loadUser(firebaseUser.uid);
    }
  }
}
