import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:newapp/views/p.dart'; // LoginPage
import 'package:newapp/controllers/main_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  bool isLogin = prefs.getBool('isLogin') ?? false;
  String nama = prefs.getString('nama') ?? "";
  int idJurusan = prefs.getInt('id_jurusan') ?? 0;
  int idPeserta = prefs.getInt('id_peserta') ?? 0;

  runApp(MyApp(
    isLogin: isLogin,
    nama: nama,
    idJurusan: idJurusan,
    idPeserta: idPeserta,
  ));
}

class MyApp extends StatelessWidget {
  final bool isLogin;
  final String nama;
  final int idJurusan;
  final int idPeserta;

  // 🔥 PERUBAHAN DI SINI: required → optional dengan default value
  const MyApp({
    super.key,
    this.isLogin = false,        // 👈 ubah dari 'required'
    this.nama = '',              // 👈 ubah dari 'required'
    this.idJurusan = 0,          // 👈 ubah dari 'required'
    this.idPeserta = 0,          // 👈 ubah dari 'required'
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'E-BLK App',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        fontFamily: 'Roboto',
      ),
      home: isLogin
          ? MainPage(
        nama: nama,
        idJurusan: idJurusan,
        idPeserta: idPeserta,
      )
          : const LoginPage(),
    );
  }
}