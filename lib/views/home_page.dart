import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'dart:async';
import '../../controllers/controller.dart';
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
    await Future.wait([getJadwal(), cekStatusUjian()]);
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
      if (mounted) setState(() => isLoadingJadwal = false);
    }
  }

  // ✅ CEK STATUS UJIAN
  Future<void> cekStatusUjian() async {
    try {
      final res = await app.getStatusUjian(widget.idPeserta, widget.idJurusan);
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
            sudahUjian =
                data['sudah_ujian'] == true ||
                data['sudah_ujian'] == 1 ||
                data['sudah_ujian'] == "1" ||
                data['sudah_ujian'] == "true";
            loadingUjian = false;
          });
          _updateCountdown();
        }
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

  // ✅ COUNTDOWN TIMER
  void _startCountdownTimer() {
    countdownTimer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) => _updateCountdown(),
    );
  }

  void _updateCountdown() {
    if (!loadingUjian && waktuMulai != null && waktuSelesai != null) {
      final now = serverTime ?? DateTime.now();
      if (now.isBefore(waktuMulai!)) {
        final diff = waktuMulai!.difference(now);
        setState(
          () => countdownText = "Dimulai dalam ${_formatCountdown(diff)}",
        );
      } else if (now.isAfter(waktuSelesai!)) {
        setState(() => countdownText = "Waktu ujian telah berakhir");
      } else {
        final diff = waktuSelesai!.difference(now);
        setState(
          () => countdownText = "Berlangsung (${_formatCountdown(diff)} lagi)",
        );
      }
    }
  }

  String _formatCountdown(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    if (days > 0) return "${days}h ${hours}j ${minutes}m";
    if (hours > 0) return "${hours}j ${minutes}m ${seconds}d";
    if (minutes > 0) return "${minutes}m ${seconds}d";
    return "${seconds}d";
  }

  // ✅ RESPONSIVE HELPERS
  double get _screenWidth => MediaQuery.of(context).size.width;

  double get _screenHeight => MediaQuery.of(context).size.height;

  bool get _isSmallScreen => _screenWidth < 360;

  bool get _isTablet => _screenWidth >= 600;

  double _responsivePadding(double base) =>
      base *
      (_isSmallScreen
          ? 0.8
          : _isTablet
          ? 1.2
          : 1.0);

  double _responsiveFontSize(double base) =>
      base *
      (_isSmallScreen
          ? 0.9
          : _isTablet
          ? 1.1
          : 1.0);

  // ✅ BUTTON & STATUS HELPERS
  Color _getButtonColor() {
    if (loadingUjian) return Colors.grey[400]!;
    if (sudahUjian) return Colors.green.withOpacity(0.6);
    final now = serverTime ?? DateTime.now();
    if (waktuMulai == null || waktuSelesai == null) return Colors.grey[400]!;
    if (now.isBefore(waktuMulai!)) return Colors.orange.withOpacity(0.6);
    if (now.isAfter(waktuSelesai!)) return Colors.red.withOpacity(0.6);
    return Colors.blue;
  }

  bool _isButtonActive() {
    if (loadingUjian || sudahUjian) return false;
    final now = serverTime ?? DateTime.now();
    return waktuMulai != null &&
        waktuSelesai != null &&
        now.isAfter(waktuMulai!) &&
        now.isBefore(waktuSelesai!);
  }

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
    if (title.contains('Habis') || title.contains('Berakhir'))
      return Colors.red;
    return Colors.blue;
  }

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
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            SoalPage(idPeserta: widget.idPeserta, idJurusan: widget.idJurusan),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          var tween = Tween(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeInOut));
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    const namaHari = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
    const namaBulan = [
      "",
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "Mei",
      "Jun",
      "Jul",
      "Agu",
      "Sep",
      "Okt",
      "Nov",
      "Des",
    ];
    return "${namaHari[dt.weekday % 7]}, ${dt.day} ${namaBulan[dt.month]} ${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
  }

  String _getBulan(int bulan) {
    const namaBulan = [
      "",
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "Mei",
      "Jun",
      "Jul",
      "Agu",
      "Sep",
      "Okt",
      "Nov",
      "Des",
    ];
    return namaBulan[bulan.clamp(1, 12)];
  }

  String _formatJam(dynamic waktu) {
    if (waktu == null) return "-";
    try {
      final parsed = DateTime.tryParse(waktu.toString());
      if (parsed != null)
        return "${parsed.hour.toString().padLeft(2, '0')}:${parsed.minute.toString().padLeft(2, '0')}";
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
          child: SafeArea(
            child: Column(
              children: [
                _buildHeader(),
                _buildCalendar(),
                const SizedBox(height: 20),
                _buildButtonUjian(),
                const SizedBox(height: 20),
                _buildJadwalHeader(),
                const SizedBox(height: 10),
                _buildJadwalList(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= WIDGET: HEADER (RESPONSIVE) =================
  Widget _buildHeader() {
    final headerHeight = _isTablet ? 300.0 : (_isSmallScreen ? 200.0 : 250.0);
    final titleSize = _responsiveFontSize(22);
    final subtitleSize = _responsiveFontSize(14);

    return SizedBox(
      height: headerHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/pp.png',
            fit: BoxFit.cover,
            errorBuilder: (c, e, s) => Container(color: Colors.blue[300]),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.5)],
              ),
            ),
          ),
          Positioned(
            left: _responsivePadding(20),
            top: _responsivePadding(40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      "Hello, ",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: _responsiveFontSize(18),
                      ),
                    ),
                    Text(
                      widget.nama,
                      style: TextStyle(
                        color: Colors.orange,
                        fontSize: titleSize,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Text("👋", style: TextStyle(fontSize: 22)),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  "Semangat belajar hari ini",
                  style: TextStyle(color: Colors.white, fontSize: subtitleSize),
                ),
                Text(
                  "untuk masa depan yang lebih baik",
                  style: TextStyle(color: Colors.white, fontSize: subtitleSize),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ================= WIDGET: CALENDAR (RESPONSIVE) =================
  Widget _buildCalendar() {
    return Transform.translate(
      offset: Offset(0, _isSmallScreen ? -30 : -50),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: _responsivePadding(25)),
        padding: EdgeInsets.all(_responsivePadding(10)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8),
          ],
        ),
        child: TableCalendar(
          rowHeight: 35, // 🔥 kecilkan tinggi baris
          focusedDay: today,
          firstDay: DateTime.utc(2020, 1, 1),
          lastDay: DateTime.utc(2030, 12, 31),
          selectedDayPredicate: (day) => isSameDay(day, today),
          onDaySelected: (selectedDay, focusedDay) =>
              setState(() => today = selectedDay),
          calendarStyle: CalendarStyle(
            todayDecoration: const BoxDecoration(
              color: Colors.grey,
              shape: BoxShape.circle,
            ),
            selectedDecoration: const BoxDecoration(
              color: Colors.orange,
              shape: BoxShape.circle,
            ),
            markerSizeScale: _isSmallScreen ? 0.8 : 1.0,
          ),
          headerStyle: HeaderStyle(
            formatButtonVisible: false,
            titleCentered: true,
            titleTextStyle: TextStyle(
              fontSize: _responsiveFontSize(16),
              fontWeight: FontWeight.bold,
            ),
          ),
          daysOfWeekStyle: DaysOfWeekStyle(
            weekdayStyle: TextStyle(fontSize: _responsiveFontSize(12)),
          ),
          availableGestures: _isSmallScreen
              ? AvailableGestures.verticalSwipe
              : AvailableGestures.all,
        ),
      ),
    );
  }

  // ================= WIDGET: BUTTON UJIAN (RESPONSIVE) =================
  Widget _buildButtonUjian() {
    return Transform.translate(
      offset: const Offset(0, -30), // 🔥 naik ke atas
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          _responsivePadding(20),
          0,
          _responsivePadding(20),
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Ujian Online",
              style: TextStyle(
                fontSize: _responsiveFontSize(16),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            if (!loadingUjian && countdownText.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _isButtonActive()
                      ? Colors.green[50]
                      : Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isButtonActive()
                          ? Icons.check_circle
                          : Icons.access_time,
                      size: 16,
                      color: _isButtonActive()
                          ? Colors.green
                          : Colors.orange,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        countdownText,
                        style: TextStyle(
                          fontSize: 12,
                          color: _isButtonActive()
                              ? Colors.green[800]
                              : Colors.orange[800],
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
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
                  padding: EdgeInsets.symmetric(
                    vertical: _isSmallScreen ? 14 : 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: _isButtonActive() ? 4 : 0,
                ),
                onPressed:
                _isButtonActive() || sudahUjian ? _startUjian : null,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (loadingUjian)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                          AlwaysStoppedAnimation<Color>(Colors.white),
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
                            (serverTime ?? DateTime.now())
                                .isBefore(waktuMulai!))
                            ? "Belum Tersedia"
                            : "Waktu Habis",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= WIDGET: JADWAL HEADER =================
  Widget _buildJadwalHeader() {
    return Transform.translate(
      offset: const Offset(0, -20),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: _responsivePadding(16)),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            "Jadwal Terdekat",
            style: TextStyle(
              fontSize: _responsiveFontSize(18),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  // ================= WIDGET: JADWAL LIST (RESPONSIVE) =================
  Widget _buildJadwalList() {
    if (isLoadingJadwal) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(_responsivePadding(40)),
          child: const CircularProgressIndicator(),
        ),
      );
    }
    if (jadwalList.isEmpty) {
      return Container(
        margin: EdgeInsets.symmetric(horizontal: _responsivePadding(16)),
        padding: EdgeInsets.all(_responsivePadding(30)),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              Icons.event_busy,
              size: _isSmallScreen ? 36 : 48,
              color: Colors.grey,
            ),
            const SizedBox(height: 10),
            Text(
              "Tidak ada jadwal terdekat",
              style: TextStyle(
                color: Colors.grey,
                fontSize: _responsiveFontSize(14),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }
    return Transform.translate(
      offset: const Offset(0, -20),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: _responsivePadding(16)),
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
      padding: EdgeInsets.all(_responsivePadding(15)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: _isSmallScreen ? 10 : 12,
              vertical: _isSmallScreen ? 6 : 8,
            ),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(
                  tanggal,
                  style: TextStyle(
                    fontSize: _isSmallScreen ? 18 : 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                Text(
                  bulan,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: _responsiveFontSize(12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: _responsiveFontSize(14),
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.access_time, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        waktu,
                        style: TextStyle(
                          color: Colors.blueGrey,
                          fontSize: _responsiveFontSize(12),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (desc != "-" && desc.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    desc,
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: _responsiveFontSize(11),
                    ),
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
