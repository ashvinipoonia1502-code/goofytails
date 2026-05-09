import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/images/goofytails_logo.png', height: 90),
            const SizedBox(height: 16),
            Container(
              width: 40,
              height: 3,
              decoration: BoxDecoration(
                color: AppTheme.primaryCoral,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'PREMIUM PET NUTRITION',
              style: AppTheme.caption.copyWith(
                color: AppTheme.bodyText,
                letterSpacing: 2.0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
