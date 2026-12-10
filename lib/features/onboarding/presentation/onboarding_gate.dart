import 'package:flutter/material.dart';

import 'package:alokpath/app/app_services.dart';
import 'package:alokpath/features/onboarding/presentation/onboarding_screen.dart';

/// [showIntro] সত্য হলে আগে স্বাগত-পাতা দেখায়; শেষ হলে "দেখা হয়েছে" রেখে মূল পর্দায় যায়।
class OnboardingGate extends StatefulWidget {
  const OnboardingGate({
    super.key,
    required this.showIntro,
    required this.child,
  });

  final bool showIntro;
  final Widget child;

  @override
  State<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<OnboardingGate> {
  late bool _showing = widget.showIntro;

  Future<void> _done() async {
    await AppScope.of(context).onboarding.markSeen();
    if (!mounted) return;
    setState(() => _showing = false);
  }

  @override
  Widget build(BuildContext context) {
    return _showing ? OnboardingScreen(onDone: _done) : widget.child;
  }
}