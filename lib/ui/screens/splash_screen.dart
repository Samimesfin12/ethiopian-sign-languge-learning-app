import 'package:flutter/material.dart';

import '../../app/app_colors.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryGreen,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primaryGreen,
              AppColors.darkerGreen,
            ],
          ),
        ),
        width: double.infinity,
        height: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            // Simple static splash (keeps project compiling; animations can be added later).
            const Text(
              '✋',
              style: TextStyle(fontSize: 72, color: Colors.white),
            ),
            const SizedBox(height: 12),
            const Text(
              'miliketapp',
              style: TextStyle(
                fontSize: 44,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Learn Ethiopian Sign Language',
              style: TextStyle(fontSize: 18, color: Color(0xFFEEF2F0)),
            ),
            const SizedBox(height: 4),
            const Text(
              'የኢትዮጵያ የምልክት ቋንቋ ይማሩ',
              style: TextStyle(fontSize: 14, color: Color(0xFFBFC7C3)),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: const Text(
                'Powered by Unity University',
                style: TextStyle(fontSize: 13, color: Color(0x99FFFFFF)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

