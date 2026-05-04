import 'package:flutter/material.dart';
import 'package:newapp/views//home_page.dart';
import 'package:newapp/views//riwayat_page.dart';
import 'package:newapp/views//profil_page.dart';
import 'package:newapp/views/jadwal_page.dart';

class MainPage extends StatefulWidget {
  final String nama;
  final int idJurusan;
  final int idPeserta;

  const MainPage({
    super.key,
    required this.nama,
    required this.idJurusan,
    required this.idPeserta,
  });

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int currentIndex = 0;

  late List<Widget> pages;

  @override
  void initState() {
    super.initState();

    pages = [
      HomePage(
        nama: widget.nama,
        idJurusan: widget.idJurusan,
        idPeserta: widget.idPeserta,
      ),
      RiwayatPage(
        idPeserta: widget.idPeserta,
      ),
      JadwalPage( // 🔥 TAMBAHAN BARU
        idPeserta: widget.idPeserta,
      ),
      ProfilPage(
        nama: widget.nama,
        idPeserta: widget.idPeserta,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[currentIndex],

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },

        selectedItemColor: Colors.orange,     // 🔥 warna aktif
        unselectedItemColor: Colors.grey,     // (opsional) warna tidak aktif

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: "Riwayat",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.schedule), // 🔥 ICON JADWAL
            label: "Jadwal",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profil",
          ),
        ],
      ),
    );
  }
}