import 'dart:convert';

import 'package:http/http.dart' as http;

const apiKey = 'AIzaSyA_vKmg5yYH5DOMmxHoM9oDxGq2fx_J4z0';
const dbHost = 'ae1-swe-default-rtdb.europe-west1.firebasedatabase.app';

class AuthService {
  static String? idToken;
  static String? uid;
  static String? role;

  static Future<bool> login(String email, String password) async {
    final url = Uri.https(
      'identitytoolkit.googleapis.com',
      '/v1/accounts:signInWithPassword',
      {'key': apiKey},
    );

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'email': email,
        'password': password,
        'returnSecureToken': true,
      }),
    );

    if (response.statusCode != 200) return false;

    final data = json.decode(response.body);
    idToken = data['idToken'];
    uid = data['localId'];

    // role lives in the db not in auth, so fetch the profile to get it
    final profile = await http.get(
      Uri.https(dbHost, 'users/$uid.json', {'auth': idToken}),
    );

    if (profile.statusCode != 200) {
      logout();
      return false;
    }

    final body = json.decode(profile.body);
    role = body is Map ? body['role'] as String? : null;

    // no role means we don't know which side of the app to show, so fail login
    if (role == null) {
      logout();
      return false;
    }
    return true;
  }

  // Creates a Firebase Auth account and a `users/<uid>` profile with the
  // `student` role. Returns null on success, or an error message.
  static Future<String?> register(String email, String password) async {
    final response = await http.post(
      Uri.https('identitytoolkit.googleapis.com', '/v1/accounts:signUp', {
        'key': apiKey,
      }),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'email': email,
        'password': password,
        'returnSecureToken': true,
      }),
    );

    final data = json.decode(response.body);
    if (response.statusCode != 200) {
      final err = data is Map ? data['error'] : null;
      final code = err is Map ? err['message'] as String? : null;
      return _registerError(code);
    }

    final newToken = data['idToken'] as String;
    final newUid = data['localId'] as String;

    final profile = await http.put(
      Uri.https(dbHost, 'users/$newUid.json', {'auth': newToken}),
      body: json.encode({'email': email, 'role': 'student'}),
    );
    if (profile.statusCode != 200) {
      return 'Account created but profile setup failed. Try logging in later.';
    }
    return null;
  }

  static String _registerError(String? code) {
    if (code == null) return 'Registration failed.';
    if (code.startsWith('EMAIL_EXISTS')) return 'That email is already registered.';
    if (code.startsWith('WEAK_PASSWORD')) {
      return 'Password must be at least 6 characters.';
    }
    if (code.startsWith('INVALID_EMAIL')) return 'Invalid email address.';
    return 'Registration failed ($code).';
  }

  // just wipes the stored session, nothing to tell the server
  static void logout() {
    idToken = null;
    uid = null;
    role = null;
  }
}
