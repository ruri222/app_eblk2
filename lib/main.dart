import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:newapp/views/p.dart'; // LoginPage
import 'package:newapp/controllers/main_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ DEFAULT VALUES (Fallback ke Login)
  bool isLogin = false;
  String nama = "";
  int idJurusan = 0;
  int idPeserta = 0;

  try {
    final prefs = await SharedPreferences.getInstance();

    // ✅ Baca data dengan safe access
    isLogin = prefs.getBool('isLogin') ?? false;
    nama = prefs.getString('nama') ?? "";
    idJurusan = prefs.getInt('id_jurusan') ?? 0;
    idPeserta = prefs.getInt('id_peserta') ?? 0;

    // ✅ Validasi tambahan: jika isLogin true tapi data tidak lengkap, reset ke login
    if (isLogin && (nama.isEmpty || idJurusan == 0 || idPeserta == 0)) {
      print("⚠️ Data login tidak lengkap, fallback ke LoginPage");
      isLogin = false;

      // ✅ Opsional: Clear data yang korup
      await prefs.clear();
    }

  } catch (e, stackTrace) {
    // ✅ ERROR HANDLING: Log error & fallback ke Login
    print("❌ ERROR saat inisialisasi: $e");
    print("📋 Stack trace: $stackTrace");

    // ✅ Reset semua ke default (Login)
    isLogin = false;
    nama = "";
    idJurusan = 0;
    idPeserta = 0;
  }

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

  const MyApp({
    super.key,
    this.isLogin = false,
    this.nama = '',
    this.idJurusan = 0,
    this.idPeserta = 0,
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
      // ✅ Jika error → isLogin = false → otomatis ke LoginPage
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