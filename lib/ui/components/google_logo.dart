import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Widget del logo oficial de Google
/// Fuente: https://upload.wikimedia.org/wikipedia/commons/3/3c/Google_Favicon_2025.svg
class GoogleLogo extends StatelessWidget {
  final double size;

  const GoogleLogo({
    super.key,
    this.size = 20,
  });

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/images/google_logo.svg',
      width: size,
      height: size,
    );
  }
}

