import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/api.dart';
import '../data/models.dart';

enum SessionStatus { loading, signedOut, signedIn, error }

/// Login state, the user's profile and the chosen language.
class SessionState extends ChangeNotifier {
  SessionStatus status = SessionStatus.loading;
  Profile? profile;
  String language = 'en';
  String? error;
  StreamSubscription<AuthState>? _sub;

  GoTrueClient get _auth => Supabase.instance.client.auth;

  Locale get locale => Locale(language);
  bool get isFarmer => profile?.role == 'farmer';

  Future<void> start() async {
    final prefs = await SharedPreferences.getInstance();
    language = prefs.getString('language') ?? 'en';
    _sub = _auth.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.signedOut) {
        profile = null;
        status = SessionStatus.signedOut;
        notifyListeners();
      }
    });
    if (_auth.currentSession == null) {
      status = SessionStatus.signedOut;
      notifyListeners();
    } else {
      await loadProfile();
    }
  }

  Future<void> loadProfile() async {
    try {
      profile = await Api.instance.me();
      await _setLanguage(profile!.language, persist: true);
      status = SessionStatus.signedIn;
      error = null;
    } on OfflineException {
      status = SessionStatus.error;
      error = 'offline';
    } on ApiException catch (e) {
      if (e.status == 401) {
        await _auth.signOut();
        status = SessionStatus.signedOut;
      } else {
        status = SessionStatus.error;
        error = e.message;
      }
    }
    notifyListeners();
  }

  /// Returns null on success, otherwise an error message key or text.
  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithPassword(email: email.trim(), password: password);
    } on AuthException catch (e) {
      return e.code == 'invalid_credentials' ? 'loginFailed' : e.message;
    } catch (_) {
      return 'serverUnreachable';
    }
    await loadProfile();
    return status == SessionStatus.signedIn ? null : (error == 'offline' ? 'serverUnreachable' : error);
  }

  Future<String?> register({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    String? village,
    String? district,
  }) async {
    try {
      final res = await _auth.signUp(
        email: email.trim(),
        password: password,
        data: {'full_name': fullName.trim(), 'phone': phone?.trim(), 'language': language},
      );
      if (res.session == null) return 'loginFailed';
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'serverUnreachable';
    }
    await loadProfile();
    if (status == SessionStatus.signedIn && ((village ?? '').isNotEmpty || (district ?? '').isNotEmpty)) {
      await updateProfile({'village': village?.trim(), 'district': district?.trim()});
    }
    return status == SessionStatus.signedIn ? null : 'errorGeneric';
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> updateProfile(Map<String, dynamic> fields) async {
    profile = await Api.instance.updateMe(fields);
    notifyListeners();
  }

  Future<void> changeLanguage(String code) async {
    await _setLanguage(code, persist: true);
    notifyListeners();
    if (profile != null) {
      try {
        profile = await Api.instance.updateMe({'language': code});
      } catch (_) {
        // Language is kept locally even if the server update fails.
      }
    }
  }

  Future<void> _setLanguage(String code, {bool persist = false}) async {
    language = const {'en', 'kn', 'hi'}.contains(code) ? code : 'en';
    if (persist) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('language', language);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
