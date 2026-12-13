import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class RubiksCubeView extends StatefulWidget {
  const RubiksCubeView({super.key});

  @override
  State<RubiksCubeView> createState() => _RubiksCubeViewState();
}

class _RubiksCubeViewState extends State<RubiksCubeView> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..loadFlutterAsset('assets/cube/index.html');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF121218) : const Color(0xFFF8F9FA);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      color: bgColor,
      child: WebViewWidget(controller: _controller),
    );
  }
}
