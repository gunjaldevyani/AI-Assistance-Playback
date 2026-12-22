import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app_shell.dart';
import 'widgets/playback_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<int> _letterCount;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..forward();

    _logoScale = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );
    _letterCount = IntTween(begin: 0, end: 'Playback'.length).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 0.95, curve: Curves.easeOutCubic),
      ),
    );

    _timer = Timer(const Duration(seconds: 4), () {
      if (mounted) {
        Get.offAll(() => const AppShell());
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF7CE04F), Color(0xFF72D84A)],
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final String animatedText =
                  'Playback'.substring(0, _letterCount.value.clamp(0, 'Playback'.length));
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Transform.scale(
                    scale: 0.75 + (_logoScale.value * 0.25),
                    child: const PlaybackLogo(size: 130),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    animatedText,
                    style: const TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
