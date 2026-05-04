import 'package:flutter/material.dart';

class Login extends StatelessWidget {
  const Login({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [

          // 🔵 BACKGROUND GAMBAR
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/images/ilustrasi.png"),
                fit: BoxFit.cover,
              ),
            ),
          ),

          // 🟣 GRADIENT OVERLAY
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withOpacity(0.3),
                  Color(0xFF1F4E6C).withOpacity(0.9),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // 🟠 LOGO DI POJOK KIRI ATAS
          Positioned(
            top: 40,
            left: 20,
            child: SafeArea(
              child: Image.asset(
                "assets/images/logo.png",
                width: 100,
              ),
            ),
          ),

          // 🟡 KONTEN LOGIN
          SafeArea(
            child: SingleChildScrollView(
              child: SizedBox(
                height: MediaQuery.of(context).size.height,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    const SizedBox(height: 80),

                    // ILUSTRASI
                    Image.asset(
                      "assets/images/ilustrasi.png",
                      height: 220,
                    ),

                    const SizedBox(height: 40),

                    // FORM
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: Column(
                        children: [

                          buildInput(Icons.person, "Username"),

                          const SizedBox(height: 20),

                          buildInput(Icons.lock, "Password", isPassword: true),

                          const SizedBox(height: 10),

                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Lupa Password?",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // BUTTON LOGIN
                         SizedBox(
                            width: 200,   // 👉 panjang tombol (ubah sesuai keinginan)
                            height: 35,   // 👉 tinggi tombol
                            child: ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Color(0xFFFF8C00),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              child: Text(
                                "LOGIN",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 15),

                          // REGISTER
                          SizedBox(
                            height: 5, // 👉 tinggi area
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 5,
                              runAlignment: WrapAlignment.center, // biar tetap di tengah
                              children: [
                                Text(
                                  "Belum punya akun?",
                                  style: TextStyle(color: Colors.white),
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
                          ),

                          const SizedBox(height: 30),
                        ],
                      ),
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

  // 🔧 INPUT BUILDER
  Widget buildInput(IconData icon, String hint, {bool isPassword = false}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 5,
          )
        ],
      ),
      child: TextField(
        obscureText: isPassword,
        decoration: InputDecoration(
          hintText: hint,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18),
          prefixIcon: Container(
            margin: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              shape: BoxShape.circle,
            ),
            child: Icon(icon),
          ),
        ),
      ),
    );
  }
}