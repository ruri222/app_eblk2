import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AppController {
  // ======================
  // 🔥 BASE URL (SATU SAJA!)
  // ======================
  // ✅ HARUS SESUAI: /api/mobile (karena prefix di Laravel)
  // ✅ Ganti IP dengan ipconfig laptop Anda
  static const String baseUrl = "http://172.16.110.98:8000/api/mobile";  // ======================
  // 🎯 TEXT CONTROLLER
  // ======================
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  // ======================
  // 🔔 NOTIFIKASI
  // ======================
  void showMessage(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color, duration: const Duration(seconds: 2)),
    );
  }

  // ======================
  // 🔐 LOGIN
  // ======================
  Future<Map<String, dynamic>?> login(BuildContext context) async {
    String username = usernameController.text.trim();
    String password = passwordController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      showMessage(context, "Username & Password wajib diisi!", Colors.red);
      return null;
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),  // ✅ POST /api/mobile/login
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      ).timeout(const Duration(seconds: 10));

      print('📡 Login: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['status'] == true || data['status'] == 'success') {

          final userData = {
            "nama": data['user']['name'] ?? data['user']['nama'] ?? "",
            "id_jurusan": int.tryParse(data['user']['id_jurusan']?.toString() ?? '0') ?? 0,
            "id_peserta": int.tryParse(data['user']['id_peserta']?.toString() ?? '0') ?? 0,
          };

          // 🔥 SIMPAN LOGIN DI SINI
          await simpanLogin(userData);

          showMessage(context, "Login berhasil 🎉", Colors.green);

          return userData;
        } else {
          showMessage(context, data['message'] ?? 'Login gagal', Colors.red);
        }
      }
    } catch (e) {
      print('❌ Login Error: $e');
      showMessage(context, "Koneksi gagal: $e", Colors.red);
    }
    return null;
  }


  Future<void> simpanLogin(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('isLogin', true);
    await prefs.setString('nama', data['nama']);
    await prefs.setInt('id_jurusan', data['id_jurusan']);
    await prefs.setInt('id_peserta', data['id_peserta']);
  }

  // ======================
  // 📅 GET JADWAL TERDEKAT (GET)
  // ======================
  Future<Map<String, dynamic>> getJadwalTerdekat(int idJurusan) async {
    return _get('$baseUrl/jadwal-terdekat/$idJurusan');
  }

  // ======================
  // 📅 GET JADWAL PESERTA (GET)
  // ======================
  Future<Map<String, dynamic>> getJadwal(int id) async {
    final response = await http.get(
      Uri.parse("$baseUrl/jadwal-peserta/$id"),
    );

    return jsonDecode(response.body);
  }

  // ======================
  // 👤 GET PESERTA (GET)
  // ======================

  Future<Map<String, dynamic>> getFotoPeserta(int id) async {
    return _get('$baseUrl/peserta/$id/foto');
  }
  Future<Map<String, dynamic>> getPeserta(int id) async {
    return _get('$baseUrl/peserta/$id');
  }
  // ======================
  // 🚀 STATUS UJIAN (POST - sesuai route baru)
  // ======================
  Future<Map<String, dynamic>> getStatusUjian(int idPeserta, int idJurusan) async {
    return _post('$baseUrl/get-status-ujian', {
      'id_peserta': idPeserta,
      'id_jurusan': idJurusan,
    });
  }

  // ======================
  // 📝 GET SOAL UJIAN (POST)
  // ======================
  Future<Map<String, dynamic>> getSoalUjian(int idPeserta, int idJurusan) async {
    return _post('$baseUrl/get-soal-ujian', {
      'id_peserta': idPeserta,
      'id_jurusan': idJurusan,
    });
  }

  // ======================
  // 📤 SUBMIT JAWABAN (POST)
  // ======================
  Future<Map<String, dynamic>> submitJawaban({
    required int idPeserta,
    required int idJurusan,
    required int idAdmin,
    required List<Map<String, dynamic>> jawaban,
    required String waktuJawab,
  }) async {
    return _post('$baseUrl/submit-jawaban', {
      'id_peserta': idPeserta,
      'id_jurusan': idJurusan,
      'id_admin': idAdmin,
      'jawaban': jawaban,
      'waktu_jawab': waktuJawab,
    });
  }

  // ======================
  // 🔍 CEK LAPORAN (POST)
  // ======================
  Future<Map<String, dynamic>> cekLaporan(int idPeserta, int idJurusan) async {
    return _post('$baseUrl/cek-laporan', {
      'id_peserta': idPeserta,
      'id_jurusan': idJurusan,
    });
  }

  // ======================
  // ⏰ GET WAKTU UJIAN (POST)
  // ======================
  Future<Map<String, dynamic>> getWaktuUjian(int idPeserta, int idJurusan) async {
    return _post('$baseUrl/get-waktu-ujian', {
      'id_peserta': idPeserta,
      'id_jurusan': idJurusan,
    });
  }

  // ======================
  // 🔧 HELPER: GET
  // ======================
  Future<Map<String, dynamic>> _get(String url) async {
    try {
      print('📡 GET: $url');
      final response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));

      print('📥 [${response.statusCode}] ${response.body}');
      if (response.statusCode == 200) {
        if (response.body.trim().startsWith('{') || response.body.trim().startsWith('[')) {
          return jsonDecode(response.body);
        } else {
          throw Exception('Server kirim HTML! Cek route: $url');
        }
      }
      throw Exception('HTTP ${response.statusCode}');
    } catch (e) {
      print('❌ GET Error: $e');
      rethrow;
    }
  }

  // ======================
  // 🔧 HELPER: POST
  // ======================
  Future<Map<String, dynamic>> _post(String url, Map data) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(data),
      );

      print("STATUS: ${response.statusCode}");
      print("BODY: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        return {
          'status': 'error',
          'message': response.body
        };
      }
    } catch (e) {
      return {
        'status': 'error',
        'message': e.toString()
      };
    }
  }
  Future<Map<String, dynamic>> riwayat(int idPeserta) async {
    final response = await http.post(
      Uri.parse('$baseUrl/riwayat'),
      body: {
        'id_peserta': idPeserta.toString(),
      },
    );

    return jsonDecode(response.body);
  }
//pssword
  Future<Map<String, dynamic>> sendOtp(String email) async {
    return _post('$baseUrl/send-otp', {
      'email': email,
    });
  }
  Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    return _post('$baseUrl/verify-otp', {
      'email': email,
      'otp': otp,
    });
  }
  Future<Map<String, dynamic>> resetPasswordOtp({
    required String email,
    required String password,
  }) async {
    return _post('$baseUrl/reset-password-otp', {
      'email': email,
      'password': password,
    });
  }

}