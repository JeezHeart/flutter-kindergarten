import 'package:flutter/material.dart';

class AnimationService {
  static const Duration _defaultDuration = Duration(milliseconds: 300);
  static const Curve _defaultCurve = Curves.elasticOut;

  // Bounce animation for buttons
  static AnimationController createBounceController(
    TickerProvider vsync,
    {Duration duration = _defaultDuration}
  ) {
    return AnimationController(
      duration: duration,
      vsync: vsync,
    );
  }

  static Animation<double> createBounceAnimation(AnimationController controller) {
    return Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: _defaultCurve,
    ));
  }

  // Scale animation for icons
  static AnimationController createScaleController(
    TickerProvider vsync,
    {Duration duration = _defaultDuration}
  ) {
    return AnimationController(
      duration: duration,
      vsync: vsync,
    );
  }

  static Animation<double> createScaleAnimation(AnimationController controller) {
    return Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Curves.bounceOut,
    ));
  }

  // Floating animation for clouds
  static AnimationController createFloatController(
    TickerProvider vsync,
    {Duration duration = const Duration(seconds: 3)}
  ) {
    return AnimationController(
      duration: duration,
      vsync: vsync,
    );
  }

  static Animation<Offset> createFloatAnimation(AnimationController controller) {
    return Tween<Offset>(
      begin: const Offset(0, 0),
      end: const Offset(0, -20),
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Curves.easeInOut,
    ));
  }

  // Pulse animation for success feedback
  static AnimationController createPulseController(
    TickerProvider vsync,
    {Duration duration = const Duration(milliseconds: 600)}
  ) {
    return AnimationController(
      duration: duration,
      vsync: vsync,
    );
  }

  static Animation<double> createPulseAnimation(AnimationController controller) {
    return Tween<double>(
      begin: 1.0,
      end: 1.3,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Curves.elasticOut,
    ));
  }

  // Slide animation for screen transitions
  static AnimationController createSlideController(
    TickerProvider vsync,
    {Duration duration = const Duration(milliseconds: 500)}
  ) {
    return AnimationController(
      duration: duration,
      vsync: vsync,
    );
  }

  static Animation<Offset> createSlideAnimation(AnimationController controller) {
    return Tween<Offset>(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Curves.easeOutCubic,
    ));
  }

  // Wiggle animation for fun interactions
  static AnimationController createWiggleController(
    TickerProvider vsync,
    {Duration duration = const Duration(milliseconds: 200)}
  ) {
    return AnimationController(
      duration: duration,
      vsync: vsync,
    );
  }

  static Animation<double> createWiggleAnimation(AnimationController controller) {
    return Tween<double>(
      begin: 0,
      end: 0.1,
    ).animate(CurvedAnimation(
      parent: controller,
      curve: Curves.elasticInOut,
    ));
  }
}
