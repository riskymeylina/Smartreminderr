import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // ============================================================
  // 🔧 KONFIGURASI URL - Ubah sesuai kebutuhan demo
  // ============================================================
  //
  // MODE:
  //   'auto'    → otomatis pilih berdasarkan platform (default)
  //   'wifi'    → HP fisik di WiFi yang SAMA dengan komputer
  //   'tunnel'  → HP fisik di jaringan BERBEDA (internet)
  //   'custom'  → gunakan URL custom di bawah
  //
  static const String _mode = 'wifi';

  // 📶 IP lokal komputer kamu (cek dengan: ipconfig di Windows)
  // Ganti dengan IP WiFi komputer kamu!
  static const String _localIp = '192.168.1.6'; // Computer's local IP address

  // 🌍 URL Tunnel (dari localtunnel/ngrok) untuk jaringan berbeda
  // Salin dari output terminal saat jalankan: USE_TUNNEL=true npm run dev
  static const String _tunnelUrl = 'https://smartreminder-demo.loca.lt'; // ← GANTI INI

  // 🔌 Port backend
  static const int _port = 3000;

  // ============================================================

  static String get baseUrl {
    switch (_mode) {
      case 'wifi':
        // HP fisik di WiFi yang SAMA dengan komputer
        return 'http://$_localIp:$_port/api';

      case 'tunnel':
        // HP fisik di jaringan BERBEDA (beda WiFi / data seluler)
        return '$_tunnelUrl/api';

      case 'custom':
        // URL custom - ubah sesuai kebutuhan
        return 'http://custom-url-here:$_port/api';

      case 'auto':
      default:
        if (kIsWeb) {
          return 'http://localhost:$_port/api';
        } else if (Platform.isAndroid) {
          // Cek apakah running di emulator atau HP fisik
          // HP fisik membutuhkan IP lokal komputer, bukan 10.0.2.2
          return 'http://10.0.2.2:$_port/api'; // Emulator Android
          // Untuk HP fisik (WiFi sama): return 'http://$_localIp:$_port/api';
          // Untuk HP fisik (internet):  return '$_tunnelUrl/api';
        } else {
          return 'http://localhost:$_port/api';
        }
    }
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  static Future<Map<String, String>> _getHeaders({bool authRequired = true}) async {
    final Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (authRequired) {
      final token = await getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  // GET Request
  static Future<http.Response> get(String endpoint, {bool authRequired = true}) async {
    final headers = await _getHeaders(authRequired: authRequired);
    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
    );
    return response;
  }

  // POST Request
  static Future<http.Response> post(String endpoint, Map<String, dynamic> body, {bool authRequired = true}) async {
    final headers = await _getHeaders(authRequired: authRequired);
    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
      body: jsonEncode(body),
    );
    return response;
  }

  // PUT Request
  static Future<http.Response> put(String endpoint, Map<String, dynamic> body, {bool authRequired = true}) async {
    final headers = await _getHeaders(authRequired: authRequired);
    final response = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
      body: jsonEncode(body),
    );
    return response;
  }

  // DELETE Request
  static Future<http.Response> delete(String endpoint, {bool authRequired = true}) async {
    final headers = await _getHeaders(authRequired: authRequired);
    final response = await http.delete(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
    );
    return response;
  }
}
