import 'package:flutter/material.dart';

class AppBranding extends StatelessWidget {
  final double? width;
  final double? height;
  final String? logoPath;

  const AppBranding({
    super.key,
    this.width = 120,
    this.height = 120,
    this.logoPath,
  });

  @override
  Widget build(BuildContext context) {
    final String primaryLogo = logoPath ?? 'assets/images/white_logo.png';
    final String fallbackLogo = primaryLogo.contains('white_logo')
        ? 'assets/images/logo.png'
        : 'assets/images/white_logo.png';

    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Bigger logo - matching design size
          Image.asset(
            primaryLogo,
            width: width,
            height: height,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Image.asset(
                fallbackLogo,
                width: width,
                height: height,
                fit: BoxFit.contain,
              );
            },
          ),
          const SizedBox(width: 16), // Slightly increased spacing
        ],
      ),
    );
  }
}
