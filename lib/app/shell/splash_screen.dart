import 'package:flutter/material.dart';

import '../../core/widgets/brand_logo.dart';
import 'window_caption.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Column(
      children: [
        WindowCaption(),
        Expanded(child: Center(child: BrandLogo(size: 44, showName: false))),
      ],
    ),
  );
}
