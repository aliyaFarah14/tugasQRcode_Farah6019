import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const List<Color> backgroundGradient = [
    Color(0xFFFCEEF4),
    Color(0xFFF8F6ED),
    Color(0xFFEFF6EA),
  ];

  static const Color purple = Color(0xFFA78BFA);
  static const Color purpleDark = Color(0xFF6D4FC4);
  static const Color purpleSoft = Color(0xFFEDE6FB);

  static const List<Color> purpleGradient = [
    Color(0xFFC9A9F5),
    Color(0xFFA78BFA),
  ];

  static const Color success = Color(0xFF4CAF50);
  static const Color danger = Color(0xFFE57373);
  static const Color warning = Color(0xFFFFB74D);
}

class GradientBackground extends StatelessWidget {
  final Widget child;
  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.backgroundGradient,
        ),
      ),
      child: child,
    );
  }
}

class GradientButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  const GradientButton({
    super.key,
    required this.label,
    this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bool aktif = onPressed != null;
    return Opacity(
      opacity: aktif ? 1 : 0.5,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: AppColors.purpleGradient),
            borderRadius: BorderRadius.circular(30),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(30),
            onTap: onPressed,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: Colors.white, size: 18),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FooterNote extends StatelessWidget {
  const FooterNote({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Divider(),
        SizedBox(height: 8),
        Text(
          "© 2026 CampouzPass • All rights reserved",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 11, color: Colors.black45),
        ),
      ],
    );
  }
}