import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class BackgroundDecor extends StatelessWidget {
  const BackgroundDecor({super.key});

  Widget _leaf(double size, double angle, {double alpha = 0.22}) {
    return Transform.rotate(
      angle: angle,
      child: Icon(
        Icons.eco_rounded,
        size: size,
        color: AppTheme.green.withValues(alpha: alpha),
      ),
    );
  }

  Widget _blob(double size, double alpha) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppTheme.lightGreen.withValues(alpha: alpha),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(top: -70, right: -70, child: _blob(240, 0.7)),
          Positioned(top: 260, left: -110, child: _blob(220, 0.35)),
          Positioned(bottom: -90, left: -70, child: _blob(300, 0.65)),
          Positioned(bottom: 120, right: -60, child: _blob(200, 0.4)),
          Positioned(top: 40, right: 20, child: _leaf(64, 0.5)),
          Positioned(top: 120, right: -6, child: _leaf(48, 1.1, alpha: 0.16)),
          Positioned(bottom: 90, left: 8, child: _leaf(76, -0.6)),
          Positioned(bottom: 40, right: 12, child: _leaf(60, 2.4, alpha: 0.18)),
        ],
      ),
    );
  }
}