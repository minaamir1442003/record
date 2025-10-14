import 'package:egaby_app/futures/home/view/home_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:timer_count_down/timer_count_down.dart';
import 'package:timer_count_down/timer_controller.dart';

class OtpScreen extends StatefulWidget {
  final String email;
  final String phone;

  const OtpScreen({super.key, required this.email, required this.phone});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  String enteredOtp = "";
  final CountdownController _countdownController = CountdownController(
    autoStart: true,
  );

  void _verifyOtp() {
    if (enteredOtp.length == 4) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("✅ Verified Successfully!")));
      Navigator.push(context, MaterialPageRoute(builder: (context) => MainScreen(),));
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("⚠️ Please enter 4 digits")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: const Text("OTP Verification"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(25.0),
        child: Column(
          children: [
            const SizedBox(height: 40),
            const Text(
              "Enter the 4-digit code sent to your phone",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 30),

            // ✅ Otp Text Field من الباكدج
            OtpTextField(
              numberOfFields: 4,
              borderColor: Colors.blue,
              focusedBorderColor: Colors.blueAccent,
              showFieldAsBox: true,
              fieldWidth: 60,
              borderRadius: BorderRadius.circular(10),
              textStyle: const TextStyle(fontSize: 20),
              onSubmit: (code) {
                setState(() => enteredOtp = code);
              },
            ),

            const SizedBox(height: 40),

            // ✅ المؤقت من الباكدج
            Countdown(
              controller: _countdownController,
              seconds: 30,
              build:
                  (_, double time) => Text(
                    time > 0
                        ? "Resend code in ${time.toInt()} sec"
                        : "Didn’t get the code?",
                    style: const TextStyle(color: Colors.grey, fontSize: 16),
                  ),
              interval: const Duration(seconds: 1),
              onFinished: () {
                setState(() {}); // عشان يعيد بناء الواجهة لما المؤقت يخلص
              },
            ),

            const SizedBox(height: 20),

            // ✅ زر إعادة الإرسال بعد انتهاء المؤقت
            Builder(
              builder: (context) {
                if (_countdownController.isCompleted == true) {
                  return TextButton(
                    onPressed: () {
                      _countdownController.restart();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("📩 Code resent")),
                      );
                    },
                    child: const Text("Resend Code"),
                  );
                }
                return const SizedBox.shrink();
              },
            ),

            const Spacer(),

            // ✅ زر التحقق
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                padding: const EdgeInsets.symmetric(
                  horizontal: 80,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: _verifyOtp,
              child: const Text(
                "Verify",
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
