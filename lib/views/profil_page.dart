import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../controllers/controller.dart';
import 'p.dart';  // ✅ Perbaiki path di sini

class ProfilPage extends StatefulWidget {
  final String nama;
  final int idPeserta;

  const ProfilPage({
    super.key,
    required this.nama,
    required this.idPeserta,
  });

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final AppController app = AppController();
  Map<String, dynamic>? data;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    getData();
  }
  Future<Map<String, dynamic>> _get(String url) async {
    try {
      print("📡 GET: $url");

      final response = await http.get(Uri.parse(url));

      print("📥 STATUS: ${response.statusCode}");
      print("📥 BODY: ${response.body}");

      return jsonDecode(response.body);
    } catch (e, stackTrace) {
      print("❌ ERROR: $e");
      print(stackTrace);
      throw Exception(e);
    }
  }
  // ✅ PINDAHKAN SEMUA METHOD KE DALAM CLASS
  Future<void> getData() async {
    try {
      final res = await app.getPeserta(widget.idPeserta);

      // 🔥 ambil foto (optional)
      try {
        final foto = await app.getFotoPeserta(widget.idPeserta);
        res['data']['foto_url'] = foto['foto_url'];
      } catch (e) {
        print("Foto error: $e");
        res['data']['foto_url'] = null;
      }

      print("DATA: $res");

      setState(() {
        data = res['data'];
        loading = false;
      });

    } catch (e) {
      print("ERROR DATA: $e");
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          // ================= BACKGROUND =================
          Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/images/cek.png',
                  fit: BoxFit.cover,
                ),
              ),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        const Color(0xFF0B3C5D).withOpacity(1.0),
                        const Color(0xFF1F4E6D).withOpacity(0.8),
                        Colors.black.withOpacity(0.3),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          Positioned(
            top: 100,
            right: 30,
            child: _dotGrid(),
          ),

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 30),

                CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.orange,
                  child: CircleAvatar(
                    radius: 55,
                    backgroundImage: data?['foto_url'] != null
                        ? NetworkImage(data!['foto_url'])
                        : const AssetImage("assets/profile.png") as ImageProvider,
                    onBackgroundImageError: (_, __) {
                      print("Gagal load gambar");
                    },
                  ),
                ),

                const SizedBox(height: 15),

                // 🔥 NAMA DARI API
                Text(
                  data?['nama_peserta'] ?? widget.nama,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                // 🔥 ID PESERTA DINAMIS
                Text(
                  "No.Pendaftaran: ${widget.idPeserta}",
                  style: const TextStyle(color: Colors.white70),
                ),

                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blue[800],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    "Teknik Informatika",
                    style: TextStyle(color: Colors.white),
                  ),
                ),

                const SizedBox(height: 30),

                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          dataLine("Nama", data?['nama_peserta']),
                          dataLine("Alamat", data?['alamat']),
                          dataLine("Jenis Kelamin", data?['jenis_kelamin']),
                          dataLine("Tanggal Lahir", data?['tgl_lahir']),
                          dataLine("NIK", data?['NIK']),
                          dataLine("No. HP", data?['NO_HP']),
                          dataLine("Email", data?['email']),
                          dataLine("Password", "********"),

                          const SizedBox(height: 25),

                          GestureDetector(
                          onTap: () async {
                          bool? confirm = await showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                          title: const Text("Logout"),
                          content: const Text("Yakin ingin logout?"),
                          actions: [
                          TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text("Batal"),
                          ),
                          TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text("Logout"),
                          ),
                          ],
                          ),
                          );

                          if (confirm == true) {
                          await logout();
                          }
                          },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 25, vertical: 10),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                "Logout",
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget dataLine(String label, dynamic value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value?.toString() ?? "-",
          style: const TextStyle(
            color: Colors.black,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Divider(
          color: Colors.grey.withOpacity(0.3),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _dotGrid() {
    return Column(
      children: List.generate(
        5,
            (i) => Row(
          children: List.generate(
            5,
                (j) => Container(
              margin: const EdgeInsets.all(2),
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                color: Colors.white30,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.clear(); // 🔥 hapus semua session login

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
          (route) => false,
    );
  }
} // ✅ Closing brace class _ProfilPageState di SINI