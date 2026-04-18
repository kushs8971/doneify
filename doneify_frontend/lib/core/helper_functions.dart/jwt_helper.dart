import 'dart:convert';

class JwtHelper {

static bool isTokenExpired(String token) {
  final parts = token.split('.');
  if (parts.length != 3) return true;

  final payload = parts[1];
  final decoded = String.fromCharCodes(
    base64Url.decode(base64Url.normalize(payload)),
  );

  final data = jsonDecode(decoded);
  final exp = data['exp'];

  final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

  return exp < now;
}

}