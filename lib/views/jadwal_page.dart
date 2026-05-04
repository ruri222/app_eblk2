import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
// ✅ PERBAIKI IMPORT PATH (naik 2 level dari views/ ke lib/)
import '../../controllers/controller.dart';

class JadwalPage extends StatefulWidget {
  final int idPeserta;

  const JadwalPage({super.key, required this.idPeserta});

  @override
  State<JadwalPage> createState() => _JadwalPageState();
}

class _JadwalPageState extends State<JadwalPage> {
  // ✅ Tambahkan type annotation agar lebih aman
  List<dynamic> jadwalList = [];
  bool isLoading = true;

  // ================= API =================
  final AppController app = AppController();

  Future<void> getJadwal() async {
    try {
      final res = await app.getJadwal(widget.idPeserta);

      print("DATA API: $res");

      if (res['data'] != null && res['data'] is List) {
        setState(() {
          jadwalList = res['data'];
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      print("ERROR API: $e");
      setState(() => isLoading = false);

      // ✅ Opsional: tampilkan snackbar error ke user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal memuat jadwal: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    getJadwal();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: Stack(
        children: [

          // ================= HEADER =================
          SizedBox(
            height: 260,
            width: double.infinity,
            child: Stack(
              children: [

                // 🔥 BACKGROUND IMAGE
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/pp.png',
                    fit: BoxFit.cover,
                  ),
                ),

                // 🔥 OVERLAY GELAP
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.5),
                  ),
                ),

                // 🔥 TEXT + BACK BUTTON
                Positioned(
                  top: 50,
                  left: 16,
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.arrow_back, color: Colors.white),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        "Jadwal",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const Positioned(
                  top: 100,
                  left: 16,
                  child: Text(
                    "Berikut adalah jadwal pelatihan\n"
                        "yang kamu ikuti\nBLK NGANJUK",
                    style: TextStyle(color: Colors.white),
                  ),
                ),

                // 🔥 GARIS ORANGE MELENGKUNG
                Positioned(
                  bottom: 40,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(50),
                      ),
                    ),
                  ),
                ),

                // 🔥 CURVE PUTIH
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 60,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(0),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ================= CARD PUTIH =================
          Transform.translate(
            offset: const Offset(0, 200),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(30),
                ),
              ),
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : jadwalList.isEmpty
                  ? const Center(child: Text("Tidak ada jadwal"))
                  : SingleChildScrollView(
                child: Column(
                  children: jadwalList.map((j) {
                    return jadwalItem(
                      formatJam(j['waktu_mulai']),
                      formatJam(j['waktu_selesai']),
                      j['nama_jadwal'] ?? "-",
                      j['lokasi'] ?? "Ruang",
                      j['keterangan'] ?? "-",
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= FORMAT JAM =================
  String formatJam(String waktu) {
    try {
      if (waktu == null || waktu.length < 16) return "-";
      return waktu.substring(11, 16);
    } catch (e) {
      return "-";
    }
  }

  // ================= CARD ITEM =================
  Widget jadwalItem(
      String start,
      String end,
      String title,
      String lokasi,
      String desc,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [

          // JAM
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xffEAF4FB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  start,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xff1E4B73),
                  ),
                ),
                Text(
                  end,
                  style: const TextStyle(color: Color(0xff1E4B73)),
                ),
              ],
            ),
          ),

          const SizedBox(width: 15),

          // DETAIL
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  lokasi,
                  style: const TextStyle(color: Colors.blueGrey),
                ),
                const SizedBox(height: 3),
                Text(
                  desc,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}