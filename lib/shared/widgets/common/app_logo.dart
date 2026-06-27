import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.bluePrimary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Icon(Icons.local_hospital, color: Colors.white, size: size * 0.6),
          ),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'SUS',
              style: TextStyle(
                fontSize: size * 0.55,
                fontWeight: FontWeight.w900,
                color: AppColors.bluePrimary,
                letterSpacing: 1.5,
                height: 1.0,
              ),
            ),
            Text(
              'BOLIVIA',
              style: TextStyle(
                fontSize: size * 0.28,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                letterSpacing: 2.0,
                height: 1.0,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
