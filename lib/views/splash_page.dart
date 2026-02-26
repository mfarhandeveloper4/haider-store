import 'dart:async';

import 'package:flutter/material.dart';
import 'package:haider_store/views/bottom_nav_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  static const String _fullText = "WELCOME TO APPLE HT ACCESSORY STORE";
  String _visibleText = "";
  Timer? _typingTimer;

  @override
  void initState() {
    super.initState();
    _startTypingAnimation();
    load();
  }

  load() {
    Future.delayed(const Duration(seconds: 3)).then((value) {
      if (!mounted) {
        return;
      }
      Navigator.push(context, MaterialPageRoute(builder: (_) => HomePage()));
    });
  }

  void _startTypingAnimation() {
    int index = 0;
    _typingTimer = Timer.periodic(const Duration(milliseconds: 60), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (index >= _fullText.length) {
        timer.cancel();
        return;
      }

      setState(() {
        index += 1;
        _visibleText = _fullText.substring(0, index);
      });
    });
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          _visibleText,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.black,
            fontSize: 30,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
