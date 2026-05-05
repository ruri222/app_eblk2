import 'package:flutter/material.dart';
import 'package:newapp/views/home_page.dart';
import 'package:newapp/views/riwayat_page.dart';
import 'package:newapp/views/profil_page.dart';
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
  PageController? _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: currentIndex);
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  void _onTabTapped(int index) {
    setState(() {
      currentIndex = index;
    });
    _pageController?.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pageController == null
          ? const Center(child: CircularProgressIndicator())
          : PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        physics: const BouncingScrollPhysics(),
        children: [
          HomePage(
            nama: widget.nama,
            idJurusan: widget.idJurusan,
            idPeserta: widget.idPeserta,
          ),
          RiwayatPage(idPeserta: widget.idPeserta),
          JadwalPage(idPeserta: widget.idPeserta),
          ProfilPage(
            nama: widget.nama,
            idPeserta: widget.idPeserta,
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: _onTabTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: "Riwayat",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.schedule_outlined),
            activeIcon: Icon(Icons.schedule),
            label: "Jadwal",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outlined),
            activeIcon: Icon(Icons.person),
            label: "Profil",
          ),
        ],
      ),
    );
  }
}