import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class HelpSupportDialog extends StatelessWidget {
  const HelpSupportDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      backgroundColor: isDark ? AppColors.darkCard : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        'Help & Support',
        style: TextStyle(
          color: isDark ? Colors.white : Colors.black,
          fontFamily: 'Inter',
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Website:',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              fontSize: 14,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'progressivebyte.com',
            style: TextStyle(
              color: AppColors.theme,
              fontWeight: FontWeight.w500,
              fontSize: 15,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Provider:',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              fontSize: 14,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Progressive Byte Ltd.',
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black,
              fontWeight: FontWeight.w500,
              fontSize: 15,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Developer:',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              fontSize: 14,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Md. Abdul Hamim',
            style: TextStyle(
              color: isDark ? Colors.white : Colors.black,
              fontWeight: FontWeight.w500,
              fontSize: 15,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Software Developer | Flutter',
            style: TextStyle(
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              fontWeight: FontWeight.normal,
              fontSize: 13,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'hamim.leon@gmail.com',
            style: TextStyle(
              color: AppColors.theme,
              fontWeight: FontWeight.w500,
              fontSize: 14,
              fontFamily: 'Inter',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            'Close',
            style: TextStyle(
              color: AppColors.theme,
              fontWeight: FontWeight.bold,
              fontFamily: 'Inter',
            ),
          ),
        ),
      ],
    );
  }
}
