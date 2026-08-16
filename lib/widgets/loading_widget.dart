import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class CustomLoadingWidget extends StatelessWidget {
  final double size;
  final Color color;

  const CustomLoadingWidget({
    super.key,
    this.size = 35.0,
    this.color = Colors.black,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SpinKitThreeBounce(
        color: color,
        size: size,
      ),
    );
  }
}

// Full Screen Overlay Loading (Buttons/Api calls ke liye)
class FullScreenLoader extends StatelessWidget {
  const FullScreenLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.3),
      child: const Center(
        child: SpinKitFadingCube(
          color: Colors.white,
          size: 45.0,
        ),
      ),
    );
  }
}