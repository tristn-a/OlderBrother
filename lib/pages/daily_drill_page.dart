import 'dart:async';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'progress_service.dart';

class DailyDrillPage extends StatefulWidget {
  final String title;
  final String instructions;
  final int jsStageId;

  const DailyDrillPage({
    super.key,
    required this.title,
    required this.instructions,
    required this.jsStageId,
  });

  @override
  State<DailyDrillPage> createState() => _DailyDrillPageState();
}

class _DailyDrillPageState extends State<DailyDrillPage> {
  late final WebViewController _controller;
  bool _isWebViewReady = false;
  bool _isDrillComplete = false;

  Timer? _timer;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..addJavaScriptChannel(
        'CubeCourseBridge',
        onMessageReceived: (JavaScriptMessage message) {
          _handleCubeEvent(message.message);
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            setState(() => _isWebViewReady = true);
            _controller.runJavaScript(
              'window.setStage(${widget.jsStageId}, true);',
            );
          },
        ),
      )
      ..loadFlutterAsset('assets/cube/index.html');
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_isDrillComplete) {
        setState(() => _elapsedSeconds++);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _formattedTime {
    final mins = (_elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (_elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  Future<void> _handleCubeEvent(String event) async {
    if (!mounted || _isDrillComplete) return;

    if (event.startsWith('STAGE_COMPLETE:')) {
      final completedStage = int.tryParse(event.split(':')[1]) ?? -1;
      if (completedStage == widget.jsStageId) {
        _timer?.cancel();
        setState(() => _isDrillComplete = true);
        await ProgressService.instance.recordPracticeActivity();
      }
    }
  }

  void _resetDrill() {
    if (!_isWebViewReady) return;
    setState(() {
      _isDrillComplete = false;
      _elapsedSeconds = 0;
    });
    _startTimer();
    _controller.runJavaScript('window.setStage(${widget.jsStageId}, true);');
  }

  void _flipCube() {
    if (!_isWebViewReady) return;
    _controller.runJavaScript('window.flipCube();');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bg = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: 'Exit Drill',
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                widget.title,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Live Stopwatch Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _isDrillComplete
                    ? const Color(0xFF15803D).withValues(alpha: 0.12)
                    : colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                _formattedTime,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: _isDrillComplete
                      ? const Color(0xFF15803D)
                      : colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _resetDrill,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Reset Drill',
          ),
        ],
      ),
      body: Column(
        children: [
          // TOP HALF: Isolated 3D Cube
          Expanded(
            flex: 5,
            child: WebViewWidget(controller: _controller),
          ),

          // BOTTOM HALF: Focused Drill Card
          Expanded(
            flex: 4,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                border: Border(
                  top: BorderSide(color: colorScheme.outlineVariant),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _isDrillComplete
                                ? const Color(0xFF15803D)
                                : colorScheme.primary,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _isDrillComplete
                                ? 'DRILL COMPLETE'
                                : 'QUICK PRACTICE DRILL',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const Spacer(),
                        ActionChip(
                          avatar: Icon(
                            Icons.swap_vert_rounded,
                            size: 16,
                            color: colorScheme.primary,
                          ),
                          label: const Text(
                            'Flip Cube',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          onPressed: _flipCube,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _isDrillComplete
                          ? 'Done in $_formattedTime!'
                          : widget.title,
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Text(
                          _isDrillComplete
                              ? 'Your daily practice streak has been updated. Close out whenever you\'re ready!'
                              : widget.instructions,
                          style: TextStyle(
                            fontSize: 14.5,
                            height: 1.45,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton.icon(
                        onPressed: _isDrillComplete
                            ? () => Navigator.pop(context, true)
                            : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF15803D),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: Icon(
                          _isDrillComplete
                              ? Icons.check_circle_rounded
                              : Icons.bolt_rounded,
                        ),
                        label: Text(
                          _isDrillComplete
                              ? 'Finish & Close Drill'
                              : 'Solve Drill to Complete',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
