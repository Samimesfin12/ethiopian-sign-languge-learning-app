import 'package:flutter/material.dart';

import '../../app/app_colors.dart';

class AiPracticeComingSoonScreen extends StatelessWidget {
  const AiPracticeComingSoonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgGray,
      appBar: AppBar(
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        title: const Text('AI Practice'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.smart_toy, size: 72, color: AppColors.primaryGreen),
              const SizedBox(height: 12),
              Text(
                'Coming soon',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.textDark),
              ),
              const SizedBox(height: 8),
              Text(
                'AI Practice Mode (camera feedback) will be added in a later version.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54, fontSize: 14),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14)),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Back'),
              )
            ],
          ),
        ),
      ),
    );
  }
}

