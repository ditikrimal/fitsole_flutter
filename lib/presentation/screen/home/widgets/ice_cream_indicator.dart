import 'dart:async';
import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:fitsole_flutter/presentation/themes/colors_frave.dart';
import 'package:flutter/material.dart';

class FancyCircularRefreshIndicator extends StatefulWidget {
  final Widget child;
  final IndicatorController? controller;

  const FancyCircularRefreshIndicator({
    Key? key,
    required this.child,
    this.controller,
  }) : super(key: key);

  @override
  State<FancyCircularRefreshIndicator> createState() =>
      _FancyCircularRefreshIndicatorState();
}

class _FancyCircularRefreshIndicatorState
    extends State<FancyCircularRefreshIndicator> with TickerProviderStateMixin {
  static const double _indicatorSize = 100.0;

  late AnimationController _animationController;
  late AnimationController _logoAnimationController;
  late Animation<double> _rotationAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize animation controllers
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _logoAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    // Define rotation animation
    _rotationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.linear),
    );

    // Define scale animation for the logo
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(
          parent: _logoAnimationController, curve: Curves.easeInOut),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomRefreshIndicator(
      controller: widget.controller,
      offsetToArmed: _indicatorSize,
      onRefresh: () {
        _animationController.repeat();
        _logoAnimationController.repeat(reverse: true);
        return Future.delayed(const Duration(seconds: 2), () {
          _animationController.stop();
          _logoAnimationController.stop();
        });
      },
      child: widget.child,
      builder: (
        BuildContext context,
        Widget child,
        IndicatorController controller,
      ) {
        return Stack(
          alignment: Alignment.topCenter,
          children: <Widget>[
            if (!controller.isIdle)
              Positioned(
                top: 20.0 * controller.value,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Circular progress indicator
                    AnimatedBuilder(
                      animation: _animationController,
                      builder: (context, child) {
                        return Transform.rotate(
                          angle: _rotationAnimation.value *
                              6.28, // 360 degrees in radians
                          child: child,
                        );
                      },
                      child: CircularProgressIndicator(
                        strokeWidth: 8.0,
                        valueColor: AlwaysStoppedAnimation<Color>(
                            ColorsFrave.primaryColorFitsole),
                        backgroundColor: Colors.transparent,
                      ),
                    ),
                    // Logo animation
                    AnimatedBuilder(
                      animation: _logoAnimationController,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _scaleAnimation.value,
                          child: child,
                        );
                      },
                      child: Image.asset(
                        'assets/fraved_logo_circle.png', // Replace with your logo path
                        width: 40,
                        height: 40,
                      ),
                    ),
                  ],
                ),
              ),
            Transform.translate(
              offset: Offset(0, 100.0 * controller.value),
              child: child,
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _logoAnimationController.dispose();
    super.dispose();
  }
}
