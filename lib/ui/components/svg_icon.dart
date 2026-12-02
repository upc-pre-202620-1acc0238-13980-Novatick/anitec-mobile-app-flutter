import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// An ANITEC vector drawable converted from the Android vector XML.
class SvgIcon extends StatelessWidget {
  const SvgIcon(this.name, {super.key, this.size, this.width, this.height, this.color});

  final String name;
  final double? size;
  final double? width;
  final double? height;
  final Color? color;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
        'assets/icons/$name.svg',
        width: width ?? size,
        height: height ?? size,
        colorFilter: color == null ? null : ColorFilter.mode(color!, BlendMode.srcIn),
      );
}

/// Same asset, but exposed for tests that assert resource existence.
String iconAsset(String name) => 'assets/icons/$name.svg';
