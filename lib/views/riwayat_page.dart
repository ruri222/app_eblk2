import 'package:flutter/material.dart';
import '../../controllers/controller.dart';

class RiwayatPage extends StatefulWidget {
  final int idPeserta;

  const RiwayatPage({super.key, required this.idPeserta});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  final AppController controller = AppController();

  Map<String, dynamic>? _laporanData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    try {
      final response = await controller.riwayat(widget.idPeserta);

      if (response['status'] != 'success') {
        throw Exception(response['message']);
      }

      setState(() {
        _laporanData = response['data'];
        _isLoading = false;
      });

    } catch (e) {
      print("ERROR: $e");
      setState(() => _isLoading = false);
    }
  }

  String getPredikat(int poin) {
    if (poin >= 90) return "Sangat Baik";
    if (poin >= 75) return "Baik";
    if (poin >= 60) return "Cukup";
    return "Perlu Perbaikan";
  }

  Widget statItem(int value, String label, Color color) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// BACKGROUND
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/cek.png"),
                fit: BoxFit.cover,
              ),
            ),
          ),

          /// OVERLAY
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.blue.shade900.withOpacity(0.85),
                  Colors.black.withOpacity(0.6),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          SafeArea(
            child: _isLoading
                ? const Center(
              child: CircularProgressIndicator(color: Colors.orange),
            )
                : Center(
              child: Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(25),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    )
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.emoji_events,
                        color: Colors.orange, size: 60),

                    const SizedBox(height: 10),

                    const Text(
                      "Hasil Ujian",
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),

                    const SizedBox(height: 10),

                    /// NILAI
                    Text(
                      "${_laporanData?['total_poin'] ?? 0}",
                      style: const TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),

                    const SizedBox(height: 10),

                    /// PREDIKAT
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        getPredikat(
                            _laporanData?['total_poin'] ?? 0),
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold),
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// STAT
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceEvenly,
                      children: [
                        statItem(
                          _laporanData?['total_benar'] ?? 0,
                          "Benar",
                          Colors.green,
                        ),
                        statItem(
                          _laporanData?['total_salah'] ?? 0,
                          "Salah",
                          Colors.red,
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    /// TANGGAL
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.calendar_today, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          _laporanData?['tanggal_tes'] ?? "-",
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}