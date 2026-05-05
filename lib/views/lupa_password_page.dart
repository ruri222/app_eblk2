import 'package:flutter/material.dart';
import '../../controllers/controller.dart';
import 'otp_page.dart';

class LupaPasswordPage extends StatefulWidget {
  const LupaPasswordPage({super.key});

  @override
  State<LupaPasswordPage> createState() => _LupaPasswordPageState();
}

class _LupaPasswordPageState extends State<LupaPasswordPage> {
  final controller = AppController();
  final emailController = TextEditingController();
  bool isLoading = false;

  void kirimOtp() async {
    if (emailController.text.isEmpty) {
      controller.showMessage(context, "Email wajib diisi", Colors.red);
      return;
    }

    setState(() => isLoading = true);

    final res = await controller.sendOtp(emailController.text);

    setState(() => isLoading = false);

    print("RESPONSE OTP: $res");

    if (res != null && res['message'] == "OTP berhasil dikirim") {
      controller.showMessage(context, res['message'], Colors.green);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OtpPage(email: emailController.text),
        ),
      );
    } else {
      controller.showMessage(
        context,
        res?['message'] ?? "Gagal kirim OTP",
        Colors.red,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Lupa Password")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isLoading ? null : kirimOtp,
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Kirim OTP"),
            ),
          ],
        ),
      ),
    );
  }
}