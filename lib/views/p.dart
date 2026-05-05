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

  // ✅ RESPONSIVE HELPERS
  late double _screenWidth;
  late double _screenHeight;
  bool get _isSmallScreen => _screenWidth < 360;
  bool get _isTablet => _screenWidth >= 600;
  bool get _isPortrait => _screenHeight > _screenWidth;

  double _responsivePadding(double base) =>
      base * (_isSmallScreen ? 0.85 : _isTablet ? 1.2 : 1.0);
  double _responsiveFontSize(double base) =>
      base * (_isSmallScreen ? 0.9 : _isTablet ? 1.1 : 1.0);
  double _responsiveSize(double base) =>
      base * (_isSmallScreen ? 0.9 : _isTablet ? 1.15 : 1.0);
  double _responsiveHeight(double base) =>
      base * (_isSmallScreen ? 0.85 : _isTablet ? 1.1 : 1.0);

  @override
  Widget build(BuildContext context) {
    // ✅ GET SCREEN SIZE
    _screenWidth = MediaQuery.of(context).size.width;
    _screenHeight = MediaQuery.of(context).size.height;

    // ✅ RESPONSIVE VALUES
    final illustrationTop = _isPortrait
        ? -_responsiveHeight(150)
        : -_responsiveHeight(100);
    final illustrationHeight = _isPortrait
        ? _responsiveHeight(900)
        : _responsiveHeight(600);
    final lineartTop = _responsiveHeight(150);
    final formPadding = _responsivePadding(25);
    final containerHeight = _responsiveHeight(50);
    final buttonWidth = _responsiveSize(250);
    final buttonHeight = _responsiveHeight(45);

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
                    colors: [Color(0xffffffff), Color(0xff0b3c5d)],
                    stops: [0.1, 1.0],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
              /// LINART
              Positioned.fill(
                top: lineartTop,
                child: Opacity(
                  opacity: 0.2,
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
            top: illustrationTop,
            left: 0,
            right: 0,
            child: Image.asset(
              'assets/images/ilustrasi.png',
              height: illustrationHeight,
              fit: BoxFit.contain,
            ),
          ),

          /// ✅ FORM - POSISI LEBIH KE ATAS (SINGLE, CLEAN)
          Align(
            alignment: Alignment(0, 0.5), // 🔥 Sedikit di atas tengah
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  formPadding,  // left
                  0,            // top: 0 = form naik ke atas
                  formPadding,  // right
                  formPadding,  // bottom
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 30), // Spacer dari ilustrasi

                    /// USERNAME
                    Container(
                      height: containerHeight,
                      padding: EdgeInsets.symmetric(horizontal: _responsivePadding(20)),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            blurRadius: _responsiveSize(6),
                            offset: Offset(0, _responsiveSize(3)),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.person, color: Colors.grey, size: _responsiveSize(20)),
                          SizedBox(width: _responsivePadding(10)),
                          Expanded(
                            child: TextField(
                              controller: auth.usernameController,
                              style: TextStyle(fontSize: _responsiveFontSize(15)),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: "No pendaftaran",
                                hintStyle: TextStyle(fontSize: _responsiveFontSize(14), color: Colors.grey[400]),
                                isCollapsed: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: _responsivePadding(15)),

                    /// PASSWORD
                    Container(
                      height: containerHeight,
                      padding: EdgeInsets.symmetric(horizontal: _responsivePadding(20)),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            blurRadius: _responsiveSize(6),
                            offset: Offset(0, _responsiveSize(3)),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.lock, color: Colors.grey, size: _responsiveSize(20)),
                          SizedBox(width: _responsivePadding(10)),
                          Expanded(
                            child: TextField(
                              controller: auth.passwordController,
                              obscureText: isHidden,
                              style: TextStyle(fontSize: _responsiveFontSize(15)),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: "Password",
                                hintStyle: TextStyle(fontSize: _responsiveFontSize(14), color: Colors.grey[400]),
                                isCollapsed: true,
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () => setState(() => isHidden = !isHidden),
                            child: Icon(
                              isHidden ? Icons.visibility_off : Icons.visibility,
                              color: Colors.grey,
                              size: _responsiveSize(20),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: _responsivePadding(10)),

                    /// LUPA PASSWORD
                    GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LupaPasswordPage()),
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Lupa Password?",
                          style: TextStyle(color: Colors.white70, fontSize: _responsiveFontSize(13)),
                        ),
                      ),
                    ),

                    SizedBox(height: _responsivePadding(20)),

                    /// LOGIN BUTTON
                    SizedBox(
                      width: buttonWidth,
                      height: buttonHeight,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                          elevation: _responsiveSize(3),
                        ),
                        onPressed: () async {
                          final result = await auth.login(context);
                          print("RESULT: $result");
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
                        child: Text(
                          "LOGIN",
                          style: TextStyle(fontSize: _responsiveFontSize(16), fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                    ),

                    SizedBox(height: _responsivePadding(15)),

                    /// REGISTER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Belum punya akun? ", style: TextStyle(color: Colors.white70, fontSize: _responsiveFontSize(13))),
                        Text("Daftar", style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: _responsiveFontSize(14))),
                      ],
                    ),

                    SizedBox(height: _responsivePadding(10)),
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