import 'package:flutter/material.dart';
import '../../controllers/controller.dart';
import '../../controllers/main_page.dart';
import 'lupa_password_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool isHidden = true;
  final AppController auth = AppController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [


          /// BACKGROUND + LINART
          Stack(
            children: [
              /// GRADIENT
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xffffffff),
                      Color(0xff0b3c5d),
                    ],
                    stops: [0.1, 1.0],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),

              /// LINART
              Positioned.fill(
                top: 200, // geser ke bawah (ubah angka)
                child: Opacity(
                  opacity: 0.2, // biar samar estetik
                  child: Image.asset(
                    'assets/images/lineart.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ],
          ),

          /// IMAGE
          Positioned(

            top: -200,
            left: 0,
            right: 0,
            child: Image.asset(
              'assets/images/ilustrasi.png',
              height: 1000,
            ),
          ),

          /// FORM
          Align(
            alignment: Alignment.bottomCenter,
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    /// USERNAME
                    Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 6,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.person, color: Colors.grey),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: auth.usernameController,
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: "No pendaftaran",
                                isCollapsed: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 15),

                    /// PASSWORD
                    Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 6,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.lock, color: Colors.grey),
                          const SizedBox(width: 10),

                          Expanded(
                            child: TextField(
                              controller: auth.passwordController,
                              obscureText: isHidden,
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: "Password",
                                isCollapsed: true,
                              ),
                            ),
                          ),

                          GestureDetector(
                            onTap: () {
                              setState(() {
                                isHidden = !isHidden;
                              });
                            },
                            child: Icon(
                              isHidden
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    /// LUPA PASSWORD
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const LupaPasswordPage()),
                        );
                      },
                      child: const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Lupa Password?",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// LOGIN BUTTON
                    SizedBox(
                      width: 250,
                      height: 45,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                        ),
                        onPressed: () async {
                          final result = await auth.login(context);

                          print("RESULT: $result"); // debug

                          if (result != null) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MainPage(
                                  nama: result['nama'] ?? "",
                                  idJurusan: (result['id_jurusan'] is int)
                                      ? result['id_jurusan']
                                      : int.tryParse(result['id_jurusan'].toString()) ?? 0,
                                  idPeserta: (result['id_peserta'] is int)
                                      ? result['id_peserta']
                                      : int.tryParse(result['id_peserta'].toString()) ?? 0,
                                ),
                              ),
                            );
                          }
                        },
                        child: const Text("LOGIN"),
                      ),
                    ),

                    const SizedBox(height: 15),

                    /// REGISTER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text(
                          "Belum punya akun? ",
                          style: TextStyle(color: Colors.white70),
                        ),
                        Text(
                          "Daftar",
                          style: TextStyle(
                            color: Colors.orange,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),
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