import 'package:flutter/material.dart';
import 'dart:async';
import '../../controllers/controller.dart';
import '../../controllers/main_page.dart';

class SoalPage extends StatefulWidget {
  final int idPeserta;
  final int idJurusan;

  const SoalPage({
    super.key,
    required this.idPeserta,
    required this.idJurusan,
  });

  @override
  State<SoalPage> createState() => _SoalPageState();
}

class _SoalPageState extends State<SoalPage> {
  final AppController app = AppController();

  // ✅ STATE VARIABLES
  List<Map<String, dynamic>> soalList = [];
  Map<int, String> jawabanMap = {}; // id_seleksi -> jawaban (A/B/C/D/E)
  int currentIndex = 0;
  bool isLoading = true;
  bool isSubmitting = false;

  // ✅ TIMER & WAKTU
  DateTime? examStartTime;
  DateTime? waktuSelesai;
  Timer? timer;
  Duration sisaWaktu = Duration.zero;
  String waktuText = "00:00:00";

  // ✅ NAVIGASI
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _loadSoal();

  }

  @override
  void dispose() {
    timer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  // ✅ LOAD DATA SOAL
  Future<void> _loadSoal() async {
    try {
      final res = await app.getSoalUjian(widget.idPeserta, widget.idJurusan);

      if (res['status'] == 'success') {
        final data = res['data'];
        final List<dynamic> soalRaw = data['soal'];

        if (mounted) {
          setState(() {
            soalList = List<Map<String, dynamic>>.from(soalRaw);

            // ✅ reset index biar aman
            currentIndex = 0;

            waktuSelesai = data['waktu_selesai'] != null
                ? DateTime.tryParse(data['waktu_selesai'].toString())
                : null;

            examStartTime = DateTime.now();
            isLoading = false;
          });
          _startTimer();
        }
      } else {
        _showError(res['message'] ?? 'Gagal memuat soal');
      }
    } catch (e) {
      _showError('Koneksi gagal: $e');
    }
  }

  // ✅ START COUNTDOWN TIMER
  void _startTimer() {
    if (waktuSelesai == null) return;

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }

      final now = DateTime.now();
      sisaWaktu = waktuSelesai!.difference(now);

      if (sisaWaktu.isNegative) {
        t.cancel();
        sisaWaktu = Duration.zero;
        waktuText = "00:00:00";
        _submitOtomatis();
      } else {
        setState(() {
          waktuText = _formatDuration(sisaWaktu);
        });
      }
    });
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(d.inHours)}:${twoDigits(d.inMinutes.remainder(60))}:${twoDigits(d.inSeconds.remainder(60))}";
  }

  // ✅ PILIH JAWABAN
  void _pilihJawaban(String opsi) {
    setState(() {
      jawabanMap[soalList[currentIndex]['id_seleksi']] = opsi;
    });

    // Auto scroll ke soal berikutnya setelah 300ms (opsional, UX enhancement)
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted && currentIndex < soalList.length - 1) {
        // Bisa diaktifkan jika ingin auto-next
        // setState(() => currentIndex++);
      }
    });
  }

  // ✅ SUBMIT MANUAL
  Future<void> _submitJawaban() async {
    final belumDijawab = soalList.where((s) =>
    jawabanMap[s['id_seleksi']] == null || jawabanMap[s['id_seleksi']]!.isEmpty
    ).length;

    if (belumDijawab > 0) {
      final confirm = await _showConfirmationDialog(
        "Konfirmasi Pengumpulan",
        "Masih ada $belumDijawab soal yang belum dijawab. Yakin ingin mengumpulkan?",
      );
      if (confirm != true) return;
    } else {
      final confirm = await _showConfirmationDialog(
        "Konfirmasi Pengumpulan",
        "Semua soal sudah terjawab. Yakin ingin mengumpulkan jawaban?",
      );
      if (confirm != true) return;
    }

    await _kirimJawaban();
  }

  // ✅ SUBMIT OTOMATIS (WAKTU HABIS)
  Future<void> _submitOtomatis() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const AlertDialog(
        title: Text('⏰ Waktu Habis'),
        content: Text('Waktu ujian telah berakhir. Jawaban akan dikumpulkan otomatis.'),
      ),
    );

    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      Navigator.pop(context);
      await _kirimJawaban();
    }
  }

  // ✅ KIRIM KE API
  Future<void> _kirimJawaban() async {
    if (isSubmitting) return;

    setState(() => isSubmitting = true);

    try {
      // Format waktu jawab
      final waktuJawabDurasi = DateTime.now().difference(examStartTime!);
      final waktuJawabStr = _formatDuration(waktuJawabDurasi);

      // Format payload
      final List<Map<String, dynamic>> payloadJawaban = soalList.map((s) => {
        'id_seleksi': s['id_seleksi'],
        'jawaban': jawabanMap[s['id_seleksi']] ?? '',
      }).toList();

      final res = await app.submitJawaban(
        idPeserta: widget.idPeserta,
        idJurusan: widget.idJurusan,
        idAdmin: 1, // Sesuaikan dengan ID admin yang login/aktif
        jawaban: payloadJawaban,
        waktuJawab: waktuJawabStr,
      );

      if (res['status'] == 'success') {
        _showResultDialog(res['data']);
      } else {
        _showError(res['message'] ?? 'Gagal menyimpan jawaban');
      }
    } catch (e) {
      _showError('Error submit: $e');
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  // ✅ DIALOG HASIL
  void _showResultDialog(Map<String, dynamic> data) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 60),
              const SizedBox(height: 10),
              const Text(
                "Ujian Berhasil Dikumpulkan!",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    _resultRow("✅ Benar", "${data['total_benar']}", Colors.green),
                    const Divider(),
                    _resultRow("❌ Salah", "${data['total_salah']}", Colors.red),
                    const Divider(),
                    _resultRow("📝 Total Soal", "${data['total_soal']}", Colors.blueGrey),
                    const Divider(),
                    _resultRow("⭐ Total Poin", "${data['total_poin']}", Colors.orange),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (ctx) => MainPage(
                        nama: "Peserta", // Ganti dengan nama dari login/session
                        idJurusan: widget.idJurusan,
                        idPeserta: widget.idPeserta,
                      )),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text("Kembali ke Beranda"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _resultRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  // ✅ HELPER UI
  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  Future<bool?> _showConfirmationDialog(String title, String content) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Batal")),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("Ya")),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final currentSoal = soalList[currentIndex];
    if (currentIndex >= soalList.length) {
      currentIndex = soalList.length - 1;
    }

    if (currentIndex < 0) {
      currentIndex = 0;
    }


    final String? gambarSoal = currentSoal['gambar_soal'];
    final int totalSoal = soalList.length;
    final int answeredCount = soalList.where((s) => jawabanMap[s['id_seleksi']] != null).length;

    return WillPopScope(
      onWillPop: () async {
        final exit = await _showConfirmationDialog(
          "Keluar Ujian?",
          "Jawaban yang sudah dipilih akan hilang. Yakin ingin keluar?",
        );
        return exit ?? false;
      },
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: const Text("Ujian Online", style: TextStyle(color: Colors.white)),
          backgroundColor: Colors.blue[800],
          elevation: 0,
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.timer, size: 18, color: Colors.white),
                    const SizedBox(width: 6),
                    Text(
                      waktuText,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            // Progress Bar
            LinearProgressIndicator(
              value: (currentIndex + 1) / totalSoal,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[800]!),
              minHeight: 4,
            ),

            // Info Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Soal ${currentIndex + 1} / $totalSoal",
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: answeredCount == totalSoal ? Colors.green[100] : Colors.orange[100],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      "$answeredCount dijawab",
                      style: TextStyle(
                        color: answeredCount == totalSoal ? Colors.green[800] : Colors.orange[800],
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content Area
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Gambar Soal (Jika Ada)
                    if (gambarSoal != null && gambarSoal.isNotEmpty) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          gambarSoal,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                          loadingBuilder: (_, child, progress) {
                            if (progress == null) return child;
                            return Container(
                              height: 200,
                              color: Colors.grey[200],
                              child: const Center(child: CircularProgressIndicator()),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Text Soal
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
                      ),
                      child: Text(
                        "${currentSoal['no_soal']}. ${currentSoal['soal']}",
                        style: const TextStyle(fontSize: 16, height: 1.5),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Opsi Jawaban
                    _buildOpsiButton('A', currentSoal['opsi_a']),
                    const SizedBox(height: 10),
                    _buildOpsiButton('B', currentSoal['opsi_b']),
                    const SizedBox(height: 10),
                    _buildOpsiButton('C', currentSoal['opsi_c']),
                    const SizedBox(height: 10),
                    _buildOpsiButton('D', currentSoal['opsi_d']),
                    const SizedBox(height: 10),
                    _buildOpsiButton('E', currentSoal['opsi_e']),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),

            // Navigation & Submit Bar
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, -2))],
              ),
              child: Row(
                children: [
                  if (currentIndex > 0)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => setState(() => currentIndex--),
                        icon: const Icon(Icons.chevron_left),
                        label: const Text("Sebelumnya"),
                        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                      ),
                    ),
                  if (currentIndex > 0) const SizedBox(width: 10),

                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: currentIndex >= totalSoal - 1 ? _submitJawaban : () => setState(() => currentIndex++),
                      icon: currentIndex == totalSoal - 1 ? const Icon(Icons.check) : const Icon(Icons.chevron_right),
                      label: Text(currentIndex == totalSoal - 1 ? "Kumpulkan" : "Selanjutnya"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: currentIndex == totalSoal - 1 ? Colors.green[700] : Colors.blue[800],
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),
                  IconButton(
                    icon: const Icon(Icons.grid_view, size: 28),
                    onPressed: _showQuestionNavigator,
                    tooltip: "Lihat Navigasi Soal",
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ✅ WIDGET: OPSI JAWABAN
  Widget _buildOpsiButton(String huruf, dynamic teks) {
    if (teks == null || teks.toString().isEmpty) return const SizedBox.shrink();

    final isSelected = jawabanMap[soalList[currentIndex]['id_seleksi']] == huruf;

    return Material(
      color: isSelected ? Colors.blue[50] : Colors.white,
      borderRadius: BorderRadius.circular(12),
      elevation: isSelected ? 2 : 0.5,
      child: InkWell(
        onTap: () => _pilihJawaban(huruf),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.blue[800] : Colors.grey[300],
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    huruf,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  teks.toString(),
                  style: TextStyle(
                    fontSize: 15,
                    color: isSelected ? Colors.blue[900] : Colors.black87,
                  ),
                ),
              ),
              if (isSelected) const Icon(Icons.check_circle, color: Colors.blue, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ BOTTOM SHEET: NAVIGASI SOAl
  // ✅ BOTTOM SHEET: NAVIGASI SOAl
  void _showQuestionNavigator() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          top: 20,
          left: 16,
          right: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Navigasi Soal", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 6,
                childAspectRatio: 1,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: soalList.length,
              itemBuilder: (context, index) {
                final isSelected = index == currentIndex;
                final isAnswered = jawabanMap[soalList[index]['id_seleksi']] != null;

                return GestureDetector(
                    onTap: () {
                      if (index < soalList.length) {
                        setState(() => currentIndex = index);
                        Navigator.pop(ctx);
                      }
                    },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.blue[800] : (isAnswered ? Colors.green[100] : Colors.grey[200]),
                      borderRadius: BorderRadius.circular(8),
                      border: isSelected ? Border.all(color: Colors.blue[800]!, width: 2) : null,
                    ),
                    child: Center(
                      child: Text(
                        "${index + 1}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : (isAnswered ? Colors.green[800] : Colors.black87),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("Tutup"),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}