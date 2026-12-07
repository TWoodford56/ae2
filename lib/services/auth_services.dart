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

    final profile = await http.get(
      Uri.https(dbHost, 'users/$uid.json', {'auth': idToken}),
    );

    if (profile.statusCode != 200) {
      logout();
      return false;
    }

    final body = json.decode(profile.body);
    role = body is Map ? body['role'] as String? : null;

    if (role == null) {
      logout();
      return false;
    }
    return true;
  }

  static void logout() {
    idToken = null;
    uid = null;
    role = null;
  }
}
