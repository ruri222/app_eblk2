import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'dart:async';
import '../../controllers/controller.dart';
import 'jadwal_page.dart';
import 'soal_page.dart';

class HomePage extends StatefulWidget {
  final String nama;
  final int idJurusan;
  final int idPeserta;

  const HomePage({
    super.key,
    required this.nama,
    required this.idJurusan,
    required this.idPeserta,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AppController app = AppController();

  // ✅ STATE VARIABLES
  DateTime? waktuMulai;
  DateTime? waktuSelesai;
  DateTime? serverTime;
  bool sudahUjian = false;
  bool loadingUjian = true;
  List<dynamic> jadwalList = [];
  bool isLoadingJadwal = true;
  DateTime today = DateTime.now();

  // ✅ TIMER FOR COUNTDOWN
  Timer? countdownTimer;
  String countdownText = "";

  @override
  void initState() {
    super.initState();
    _loadData();
    _startCountdownTimer();
  }

  @override
  void dispose() {
    countdownTimer?.cancel();
    super.dispose();
  }


  // ✅ LOAD ALL DATA
  Future<void> _loadData() async {
    await Future.wait([
      getJadwal(),
      cekStatusUjian(),
    ]);
  }

  // ✅ GET JADWAL
  Future<void> getJadwal() async {
    try {
      final res = await app.getJadwalTerdekat(widget.idJurusan);

      if (mounted) {
        setState(() {
          jadwalList = res['data'] ?? [];
          isLoadingJadwal = false;
        });
      }
    } catch (e) {
      print("❌ ERROR getJadwal: $e");
      if (mounted) {
        setState(() => isLoadingJadwal = false);
      }
    }
  }

  // ✅ CEK STATUS UJIAN
  Future<void> cekStatusUjian() async {
    try {
      print("📡 Cek status ujian...");
      print("ID Peserta: ${widget.idPeserta}");
      print("ID Jurusan: ${widget.idJurusan}");

      final res = await app.getStatusUjian(
        widget.idPeserta,
        widget.idJurusan,
      );

      print("📊 RESPONSE: $res");

      if (res['status'] == 'success') {
        final data = res['data'];

        if (mounted) {
          setState(() {
            waktuMulai = data['waktu_mulai'] != null
                ? DateTime.tryParse(data['waktu_mulai'].toString())
                : null;
            waktuSelesai = data['waktu_selesai'] != null
                ? DateTime.tryParse(data['waktu_selesai'].toString())
                : null;
            serverTime = data['server_time'] != null
                ? DateTime.tryParse(data['server_time'].toString())
                : DateTime.now();

            sudahUjian = data['sudah_ujian'] == true ||
                data['sudah_ujian'] == 1 ||
                data['sudah_ujian'] == "1" ||
                data['sudah_ujian'] == "true";

            loadingUjian = false;

            print("✅ Status: sudahUjian=$sudahUjian");
            print("⏰ Mulai: $waktuMulai");
            print("⏰ Selesai: $waktuSelesai");
          });

          _updateCountdown();
        }
      } else {
        throw Exception(res['message'] ?? 'Gagal cek status');
      }
    } catch (e) {
      print("❌ ERROR cekStatusUjian: $e");
      if (mounted) {
        setState(() => loadingUjian = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Gagal memuat status: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ✅ START COUNTDOWN TIMER
  void _startCountdownTimer() {
    countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateCountdown();
    });
  }

  void _updateCountdown() {
    if (!loadingUjian && waktuMulai != null && waktuSelesai != null) {
      final now = serverTime ?? DateTime.now();

      if (now.isBefore(waktuMulai!)) {
        // Belum mulai
        final diff = waktuMulai!.difference(now);
        setState(() {
          countdownText = "Dimulai dalam ${_formatCountdown(diff)}";
        });
      } else if (now.isAfter(waktuSelesai!)) {
        // Sudah lewat
        setState(() {
          countdownText = "Waktu ujian telah berakhir";
        });
      } else {
        // Sedang berlangsung
        final diff = waktuSelesai!.difference(now);
        setState(() {
          countdownText = "Berlangsung (${_formatCountdown(diff)} lagi)";
        });
      }
    }
  }

  String _formatCountdown(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (days > 0) {
      return "${days}h ${hours}j ${minutes}m";
    } else if (hours > 0) {
      return "${hours}j ${minutes}m ${seconds}d";
    } else if (minutes > 0) {
      return "${minutes}m ${seconds}d";
    } else {
      return "${seconds}d";
    }
  }

  // ✅ GET BUTTON COLOR
  Color _getButtonColor() {
    if (loadingUjian) return Colors.grey[400]!;
    if (sudahUjian) return Colors.green.withOpacity(0.6);

    final now = serverTime ?? DateTime.now();

    if (waktuMulai == null || waktuSelesai == null) {
      return Colors.grey[400]!;
    }

    if (now.isBefore(waktuMulai!)) {
      return Colors.orange.withOpacity(0.6);
    }

    if (now.isAfter(waktuSelesai!)) {
      return Colors.red.withOpacity(0.6);
    }

    return Colors.blue;
  }

  // ✅ CHECK IF BUTTON ACTIVE
  bool _isButtonActive() {
    if (loadingUjian || sudahUjian) return false;

    final now = serverTime ?? DateTime.now();

    return waktuMulai != null &&
        waktuSelesai != null &&
        now.isAfter(waktuMulai!) &&
        now.isBefore(waktuSelesai!);
  }

  // ✅ SHOW STATUS DIALOG
  void _showStatusDialog(String title, String message, IconData icon) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Row(
          children: [
            Icon(icon, color: _getIconColor(title)),
            const SizedBox(width: 10),
            Expanded(child: Text(title)),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK', style: TextStyle(color: Colors.blue)),
          ),
        ],
      ),
    );
  }

  Color _getIconColor(String title) {
    if (title.contains('Selesai')) return Colors.green;
    if (title.contains('Belum')) return Colors.orange;
    if (title.contains('Habis') || title.contains('Berakhir')) return Colors.red;
    return Colors.blue;
  }

  // ✅ NAVIGATE TO UJIAN
  void _startUjian() async {
    if (loadingUjian) return;

    if (sudahUjian) {
      _showStatusDialog(
        "Ujian Selesai",
        "Anda sudah mengerjakan ujian ini.",
        Icons.check_circle,
      );
      return;
    }

    final now = serverTime ?? DateTime.now();

    if (waktuMulai == null || waktuSelesai == null) {
      _showStatusDialog(
        "Data Tidak Tersedia",
        "Informasi waktu ujian belum tersedia.",
        Icons.info_outline,
      );
      return;
    }

    if (now.isBefore(waktuMulai!)) {
      _showStatusDialog(
        "Belum Dimulai",
        "Ujian akan dimulai pada:\n${_formatDateTime(waktuMulai!)}\n\n${countdownText}",
        Icons.access_time,
      );
      return;
    }

    if (now.isAfter(waktuSelesai!)) {
      _showStatusDialog(
        "Waktu Berakhir",
        "Waktu ujian telah habis pada:\n${_formatDateTime(waktuSelesai!)}",
        Icons.error_outline,
      );
      return;
    }

    // ✅ AKTIF - Mulai Ujian!
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => SoalPage(
          idPeserta: widget.idPeserta,
          idJurusan: widget.idJurusan,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;
          var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);
          return SlideTransition(position: offsetAnimation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    const namaHari = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
    const namaBulan = [
      "", "Jan", "Feb", "Mar", "Apr", "Mei", "Jun",
      "Jul", "Agu", "Sep", "Okt", "Nov", "Des"
    ];
    return "${namaHari[dt.weekday % 7]}, ${dt.day} ${namaBulan[dt.month]} ${dt.year} "
        "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
  }

  String _getBulan(int bulan) {
    const namaBulan = [
      "", "Jan", "Feb", "Mar", "Apr", "Mei", "Jun",
      "Jul", "Agu", "Sep", "Okt", "Nov", "Des"
    ];
    return namaBulan[bulan.clamp(1, 12)];
  }

  String _formatJam(dynamic waktu) {
    if (waktu == null) return "-";

    try {
      final parsed = DateTime.tryParse(waktu.toString());
      if (parsed != null) {
        return "${parsed.hour.toString().padLeft(2, '0')}:${parsed.minute.toString().padLeft(2, '0')}";
      }

      return waktu.toString().substring(0, 5);
    } catch (e) {
      return "-";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              // ================= HEADER =================
              _buildHeader(),

              // ================= KALENDER =================
              _buildCalendar(),

              // ================= MENU =================
              _buildMenuSection(),

              const SizedBox(height: 20),

              // ================= BUTTON MULAI UJIAN =================
              _buildButtonUjian(),

              const SizedBox(height: 20),

              // ================= JUDUL JADWAL =================
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Jadwal Terdekat",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // ================= LIST JADWAL =================
              _buildJadwalList(),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ================= WIDGET: HEADER =================
  Widget _buildHeader() {
    return SizedBox(
      height: 250,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/pp.png',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(color: Colors.blue[300]);
            },
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.5),
                ],
              ),
            ),
          ),
          Positioned(
            left: 20,
            top: 60,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      "Hello, ",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      widget.nama,
                      style: const TextStyle(
                        color: Colors.orange,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Text("👋", style: TextStyle(fontSize: 22)),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  "Semangat belajar hari ini untuk masa depan yang lebih baik",
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= WIDGET: CALENDAR =================
  Widget _buildCalendar() {
    return Transform.translate(
      offset: const Offset(0, -50),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8),
          ],
        ),
        child: TableCalendar(
          focusedDay: today,
          firstDay: DateTime.utc(2020, 1, 1),
          lastDay: DateTime.utc(2030, 12, 31),
          selectedDayPredicate: (day) => isSameDay(day, today),
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              today = selectedDay;
            });
          },
          calendarStyle: const CalendarStyle(
            todayDecoration: BoxDecoration(
              color: Colors.orange,
              shape: BoxShape.circle,
            ),
            selectedDecoration: BoxDecoration(
              color: Colors.blue,
              shape: BoxShape.circle,
            ),
          ),
          headerStyle: const HeaderStyle(
            formatButtonVisible: false,
            titleCentered: true,
          ),
        ),
      ),
    );
  }

  // ================= WIDGET: MENU =================
  Widget _buildMenuSection() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          "Menu",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildMenuItems() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _menuItem(
          Icons.calendar_today,
          "Jadwal",
          Colors.blue,
              () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => JadwalPage(
                  idPeserta: widget.idPeserta,
                ),
              ),
            );
          },
        ),
        _menuItem(
          Icons.bar_chart,
          "Nilai",
          Colors.green,
              () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Fitur nilai segera hadir!")),
            );
          },
        ),
        _menuItem(
          Icons.person,
          "Profil",
          Colors.purple,
              () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Fitur profil segera hadir!")),
            );
          },
        ),
      ],
    );
  }

  Widget _menuItem(IconData icon, String title, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  // ================= WIDGET: BUTTON UJIAN =================
  Widget _buildButtonUjian() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Ujian Online",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (!loadingUjian && countdownText.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _isButtonActive() ? Colors.green[50] : Colors.orange[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _isButtonActive() ? Icons.check_circle : Icons.access_time,
                    size: 16,
                    color: _isButtonActive() ? Colors.green : Colors.orange,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    countdownText,
                    style: TextStyle(
                      fontSize: 12,
                      color: _isButtonActive() ? Colors.green[800] : Colors.orange[800],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _getButtonColor(),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: _isButtonActive() ? 4 : 0,
              ),
              onPressed: _isButtonActive() || sudahUjian ? _startUjian : null,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (loadingUjian)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  else if (sudahUjian)
                    const Icon(Icons.check_circle, size: 24)
                  else if (_isButtonActive())
                      const Icon(Icons.play_arrow, size: 24)
                    else
                      const Icon(Icons.lock_outline, size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      loadingUjian
                          ? "Memeriksa status..."
                          : sudahUjian
                          ? "✓ Sudah Ujian"
                          : _isButtonActive()
                          ? "Mulai Ujian Sekarang"
                          : (waktuMulai != null &&
                          (serverTime ?? DateTime.now()).isBefore(waktuMulai!))
                          ? "Belum Tersedia"
                          : "Waktu Habis",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= WIDGET: JADWAL LIST =================
  Widget _buildJadwalList() {
    if (isLoadingJadwal) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (jadwalList.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Column(
          children: [
            Icon(Icons.event_busy, size: 48, color: Colors.grey),
            SizedBox(height: 10),
            Text(
              "Tidak ada jadwal terdekat",
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: jadwalList.map((j) {
          DateTime tgl = j['waktu_mulai'] != null
              ? DateTime.tryParse(j['waktu_mulai']) ?? DateTime.now()
              : DateTime.now();

          return _scheduleCard(
            tgl.day.toString(),
            _getBulan(tgl.month),
            j['nama_jadwal'] ?? "Jadwal",
            "${_formatJam(j['waktu_mulai'])} - ${_formatJam(j['waktu_selesai'])}",
            j['keterangan'] ?? "-",
          );
        }).toList(),
      ),
    );
  }

  Widget _scheduleCard(
      String tanggal,
      String bulan,
      String title,
      String waktu,
      String desc,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5),
        ],
      ),
      child: Row(
        children: [
          // Tanggal
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(
                  tanggal,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                Text(
                  bulan,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 15),
          // Detail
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
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      waktu,
                      style: const TextStyle(color: Colors.blueGrey, fontSize: 12),
                    ),
                  ],
                ),
                if (desc != "-" && desc.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: const TextStyle(color: Colors.grey, fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}