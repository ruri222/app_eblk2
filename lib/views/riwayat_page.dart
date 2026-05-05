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
  Map<String, dynamic>? _pesertaData;
  bool _isLoading = true;

  // ✅ RESPONSIVE HELPERS
  late double _screenWidth;
  late double _screenHeight;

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
          ? 0.85
          : _isTablet
          ? 1.1
          : 1.0);

  double _responsiveSize(double base) =>
      base *
      (_isSmallScreen
          ? 0.9
          : _isTablet
          ? 1.15
          : 1.0);

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    try {
      /// 🔥 DATA RIWAYAT
      final response = await controller.riwayat(widget.idPeserta);

      /// 🔥 DATA PESERTA
      final peserta = await controller.getPeserta(widget.idPeserta);

      /// 🔥 FOTO (OPTIONAL)
      try {
        final foto = await controller.getFotoPeserta(widget.idPeserta);
        peserta['data']['foto_url'] = foto['foto_url'];
      } catch (e) {
        peserta['data']['foto_url'] = null;
      }

      setState(() {
        _laporanData = response['data'];
        _pesertaData = peserta['data'];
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

  // ✅ RESPONSIVE STAT ITEM
  Widget statItem(int value, String label) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: _responsiveFontSize(22),
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontSize: _responsiveFontSize(12),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // ✅ GET SCREEN SIZE
    _screenWidth = MediaQuery.of(context).size.width;
    _screenHeight = MediaQuery.of(context).size.height;

    final data = _laporanData;
    final peserta = _pesertaData;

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
                  const Color(0xFF0B3C5D).withOpacity(1.0),
                  const Color(0xFF1F4E6D).withOpacity(0.8),
                  Colors.transparent,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          SafeArea(
            child: _isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      color: Colors.orange,
                      strokeWidth: _responsiveSize(3),
                    ),
                  )
                : SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.all(_responsivePadding(20)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),

                          /// 🔥 PROFILE DINAMIS
                          Row(
                            children: [
                              CircleAvatar(
                                radius: _responsiveSize(28),
                                backgroundImage: peserta?['foto_url'] != null
                                    ? NetworkImage(peserta!['foto_url'])
                                    : const AssetImage("assets/images/user.png")
                                          as ImageProvider,
                              ),
                              SizedBox(width: _responsivePadding(12)),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    /// NAMA
                                    Text(
                                      peserta?['nama_peserta'] ?? "-",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: _responsiveFontSize(18),
                                        fontWeight: FontWeight.bold,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1,
                                    ),
                                    const SizedBox(height: 4),

                                    /// TANGGAL LAHIR
                                    Text(
                                      peserta?['tgl_lahir'] ?? "-",
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: _responsiveFontSize(13),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: _responsivePadding(20)),

                          /// BADGE
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: _responsivePadding(14),
                              vertical: _responsivePadding(6),
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "Nilai akhir",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: _responsiveFontSize(13),
                              ),
                            ),
                          ),

                          SizedBox(height: _responsivePadding(20)),

                          /// NILAI BESAR
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              "${data?['total_poin'] ?? 0}",
                              style: TextStyle(
                                fontSize: _responsiveSize(80),
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                          ),

                          SizedBox(height: _responsivePadding(10)),

                          /// PREDIKAT
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: _responsivePadding(16),
                              vertical: _responsivePadding(6),
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Colors.white, width: 1),
                            ),
                            child: Text(
                              getPredikat(data?['total_poin'] ?? 0),
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: _responsiveFontSize(14),
                              ),
                            ),
                          ),

                          SizedBox(height: _responsivePadding(20)),

                          /// STAT BOX
                          Container(
                            padding: EdgeInsets.symmetric(
                              vertical: _responsivePadding(15),
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(color: Colors.white),
                            ),
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                // ✅ Responsive layout untuk stat items
                                if (constraints.maxWidth < 300) {
                                  // Small screen: vertical layout
                                  return Column(
                                    children: [
                                      statItem(
                                        data?['total_benar'] ?? 0,
                                        "Benar",
                                      ),
                                      SizedBox(height: _responsivePadding(15)),
                                      statItem(
                                        data?['total_salah'] ?? 0,
                                        "Salah",
                                      ),
                                      SizedBox(height: _responsivePadding(15)),
                                      statItem(
                                        data?['total_poin'] ?? 0,
                                        "Poin",
                                      ),
                                    ],
                                  );
                                } else {
                                  // Normal/Large: horizontal layout
                                  return Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      statItem(
                                        data?['total_benar'] ?? 0,
                                        "Benar",
                                      ),
                                      statItem(
                                        data?['total_salah'] ?? 0,
                                        "Salah",
                                      ),
                                      statItem(
                                        data?['total_poin'] ?? 0,
                                        "Poin",
                                      ),
                                    ],
                                  );
                                }
                              },
                            ),
                          ),

                          SizedBox(height: _responsivePadding(20)),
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
