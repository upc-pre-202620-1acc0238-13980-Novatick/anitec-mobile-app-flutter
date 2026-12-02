import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// `CurvedHeaderShape` from `HeaderShape.kt`.
class CurvedHeaderClipper extends CustomClipper<Path> {
  const CurvedHeaderClipper();

  @override
  Path getClip(Size size) => Path()
    ..moveTo(0, 0)
    ..lineTo(size.width, 0)
    ..lineTo(size.width, size.height * 0.76)
    ..quadraticBezierTo(size.width / 2, size.height, 0, size.height * 0.76)
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// `LoginHeaderShape`.
class LoginHeaderClipper extends CustomClipper<Path> {
  const LoginHeaderClipper();

  @override
  Path getClip(Size size) => Path()
    ..moveTo(0, 0)
    ..lineTo(size.width, 0)
    ..lineTo(size.width, size.height * 0.60)
    ..cubicTo(
      size.width * 0.55,
      size.height * 0.70,
      size.width * 0.25,
      size.height * 0.95,
      0,
      size.height * 0.68,
    )
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// `RegisterHeaderShape`.
class RegisterHeaderClipper extends CustomClipper<Path> {
  const RegisterHeaderClipper();

  @override
  Path getClip(Size size) => Path()
    ..moveTo(0, 0)
    ..lineTo(size.width, 0)
    ..lineTo(size.width, size.height * 0.65)
    ..cubicTo(
      size.width * 0.65,
      size.height * 0.82,
      size.width * 0.35,
      size.height * 0.98,
      0,
      size.height * 0.78,
    )
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// `VerifyHeaderShape`.
class VerifyHeaderClipper extends CustomClipper<Path> {
  const VerifyHeaderClipper();

  @override
  Path getClip(Size size) => Path()
    ..moveTo(0, 0)
    ..lineTo(size.width, 0)
    ..lineTo(size.width, size.height * 0.78)
    ..quadraticBezierTo(size.width / 2, size.height, 0, size.height * 0.78)
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// `RancherHeaderShape`.
class RancherHeaderClipper extends CustomClipper<Path> {
  const RancherHeaderClipper();

  @override
  Path getClip(Size size) => Path()
    ..moveTo(0, 0)
    ..lineTo(size.width, 0)
    ..lineTo(size.width, size.height * 0.82)
    ..quadraticBezierTo(size.width / 2, size.height, 0, size.height * 0.82)
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// `CattleHeaderShape`.
class CattleHeaderClipper extends CustomClipper<Path> {
  const CattleHeaderClipper();

  @override
  Path getClip(Size size) => Path()
    ..moveTo(0, 0)
    ..lineTo(size.width, 0)
    ..lineTo(size.width, size.height)
    ..quadraticBezierTo(size.width / 2, size.height * 0.35, 0, size.height)
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class CattleHeaderBand extends StatelessWidget {
  const CattleHeaderBand({super.key, this.height = 30});

  final double height;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: primaryGreenAccent,
            child: SizedBox(height: MediaQuery.paddingOf(context).top),
          ),
          SizedBox(
            height: height,
            child: const HeaderShape(
              clipper: CattleHeaderClipper(),
              child: ColoredBox(color: primaryGreenAccent),
            ),
          ),
        ],
      );
}

/// Renders `child` clipped by one of the ANITEC header curves.
class HeaderShape extends StatelessWidget {
  const HeaderShape({super.key, required this.clipper, required this.child});

  final CustomClipper<Path> clipper;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipPath(clipper: clipper, child: child);
}

/// A raster illustration from `assets/images`.
class Illustration extends StatelessWidget {
  const Illustration(this.name, {super.key, this.height, this.width});

  final String name;
  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) => Image.asset(
        'assets/images/$name',
        height: height,
        width: width,
        fit: BoxFit.fill,
        alignment: Alignment.topRight,
      );
}
