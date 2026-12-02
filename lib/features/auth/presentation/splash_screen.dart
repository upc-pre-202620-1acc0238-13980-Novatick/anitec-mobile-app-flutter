import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../../ui/components/svg_icon.dart';
import '../../../ui/theme/colors.dart';
import '../../../ui/theme/typography.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onTimeout});

  final VoidCallback onTimeout;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  static const _animals = [
    'splash_ic_animal_cow',
    'splash_ic_animal_sheep',
    'splash_ic_animal_goat',
    'splash_ic_animal_pig',
    'splash_ic_animal_horse',
  ];

  late final String _animal = _animals[Random().nextInt(_animals.length)];
  late final AnimationController _controller;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..repeat(reverse: true);
    _timer = Timer(const Duration(milliseconds: 2500), widget.onTimeout);
  }

  @override
  void dispose() {
    _timer.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: primaryGreenAccent,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final eased = Curves.easeOutCubic.transform(_controller.value);
                return Transform.translate(offset: Offset(0, -12 + 24 * eased), child: child);
              },
              child: SizedBox(
                width: 180,
                height: 180,
                child: SvgIcon(_animal, size: 180),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'ANITEC',
              style: poppinsStyle(
                fontSize: 36,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
