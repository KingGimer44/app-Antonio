import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  User? _user;
  UserModel? _userProfile;
  bool _isLoading = true;

  User? get user => _user;
  UserModel? get userProfile => _userProfile;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    _initializeAuth();
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _initializeAuth() async {
    try {
      // Configurar Firebase Auth para evitar problemas con reCAPTCHA en desarrollo
      if (kDebugMode) {
        await _auth.setSettings(
          appVerificationDisabledForTesting: true,
        );
      }
    } catch (e) {
      debugPrint('Error inicializando Auth: $e');
    }
  }

  Future<void> _onAuthStateChanged(User? user) async {
    _user = user;
    if (user != null) {
      await _loadUserProfile(user.uid);
    } else {
      _userProfile = null;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadUserProfile(String uid) async {
    try {
      debugPrint('Cargando perfil para UID: $uid');
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>?;
        debugPrint('Documento encontrado: $data');
        _userProfile = UserModel.fromFirestore(doc);
        debugPrint('Perfil cargado: ${_userProfile?.nombre}, Rol: ${_userProfile?.rol}');
      } else {
        debugPrint('Documento no existe para UID: $uid');
        // Si el documento no existe, crear uno básico
        await _createBasicUserProfile(uid);
      }
    } catch (e) {
      debugPrint('Error loading user profile: $e');
    }
  }

  Future<void> _createBasicUserProfile(String uid) async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        debugPrint('Creando perfil básico para: ${user.email}');
        await _firestore.collection('users').doc(uid).set({
          'email': user.email ?? '',
          'nombre': user.displayName ?? 'Usuario',
          'rol': 'empleado',
          'telefono': '',
          'fechaCreacion': FieldValue.serverTimestamp(),
          'activo': true,
        });
        
        // Recargar el perfil después de crearlo
        await _loadUserProfile(uid);
      }
    } catch (e) {
      debugPrint('Error creating basic user profile: $e');
    }
  }

  // Método para recargar el perfil del usuario
  Future<void> reloadUserProfile() async {
    if (_user != null) {
      await _loadUserProfile(_user!.uid);
      notifyListeners();
    }
  }

  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return _getErrorMessage(e.code);
    } catch (e) {
      return 'Error inesperado: $e';
    }
  }

  Future<String?> signUp(String email, String password, UserModel userData) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (credential.user != null) {
        // Crear perfil de usuario en Firestore
        await _firestore.collection('users').doc(credential.user!.uid).set({
          'email': email,
          'nombre': userData.nombre,
          'rol': userData.rol,
          'telefono': userData.telefono,
          'fechaCreacion': FieldValue.serverTimestamp(),
          'activo': true,
        });
      }
      
      return null;
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthException: ${e.code} - ${e.message}');
      return _getErrorMessage(e.code);
    } catch (e) {
      debugPrint('Error inesperado en signUp: $e');
      return 'Error inesperado: $e';
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  String _getErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No se encontró una cuenta con este email';
      case 'wrong-password':
        return 'Contraseña incorrecta';
      case 'email-already-in-use':
        return 'Ya existe una cuenta con este email';
      case 'weak-password':
        return 'La contraseña es muy débil';
      case 'invalid-email':
        return 'Email inválido';
      case 'configuration-not-found':
        return 'Error de configuración. Intenta nuevamente.';
      case 'internal-error':
        return 'Error interno. Intenta nuevamente.';
      case 'network-request-failed':
        return 'Error de conexión. Verifica tu internet.';
      default:
        return 'Error de autenticación: $code';
    }
  }
}