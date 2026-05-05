import 'dart:async';
import 'package:flutter/material.dart';
import '../../controllers/controller.dart';

class OtpPage extends StatefulWidget {
  final String email;
  const OtpPage({super.key, required this.email});

  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final controller = AppController();

  final otpController = TextEditingController();
  final passwordController = TextEditingController();

  int seconds = 60;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  void startTimer() {
    seconds = 60;
    timer?.cancel();

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (seconds == 0) {
        t.cancel();
      } else {
        setState(() => seconds--);
      }
    });
  }

  void resendOtp() async {
    final res = await controller.sendOtp(widget.email);
    controller.showMessage(context, res['message'], Colors.green);
    startTimer();
  }

  void verifikasiDanReset() async {
    final otp = otpController.text;
    final password = passwordController.text;

    final verify = await controller.verifyOtp(widget.email, otp);

    if (verify['message'] != "OTP valid") {
      controller.showMessage(context, verify['message'], Colors.red);
      return;
    }

    final reset = await controller.resetPasswordOtp(
      email: widget.email,
      password: password,
    );

    controller.showMessage(context, reset['message'], Colors.green);

    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Verifikasi OTP")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text("OTP dikirim ke ${widget.email}"),

            TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Kode OTP"),
            ),

            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password Baru"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: verifikasiDanReset,
              child: const Text("Reset Password"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: seconds == 0 ? resendOtp : null,
              child: Text(
                seconds == 0
                    ? "Kirim Ulang OTP"
                    : "Tunggu $seconds detik",
              ),
            ),
          ],
        ),
      ),
    );
  }
}