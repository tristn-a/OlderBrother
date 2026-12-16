import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'rubiks_course_data.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'course_review_service.dart';
import 'progress_service.dart';

class RubiksCoursePage extends StatefulWidget {
  const RubiksCoursePage({super.key});

  @override
  State<RubiksCoursePage> createState() => _RubiksCoursePageState();
}

class _RubiksCoursePageState extends State<RubiksCoursePage> {
  static const String _progressKey = 'rubiks_highest_unlocked_step';
  static const String _completedKey = 'rubiks_course_completed';

  late final WebViewController _controller;
  bool _isWebViewReady = false;

  bool _isTransitioning = false;

  int _currentStepIndex = 0;
  bool _isStepCompleted = false;
  int _turnsInCurrentStep = 0;

  RubiksCourseStep get _currentStep => rubiksCourseSteps[_currentStepIndex];

  int _highestUnlockedStep = 0;
  bool _isCourseCompleted = false;

  final List<double> _speedOptions = [1.0, 0.5, 0.25];
  int _speedIndex = 0;

  double get _currentSpeed => _speedOptions[_speedIndex];

  void _cyclePlaybackSpeed() {
    setState(() {
      _speedIndex = (_speedIndex + 1) % _speedOptions.length;
    });
    if (_isWebViewReady) {
      _controller.runJavaScript('window.setPlaybackSpeed($_currentSpeed);');
    }
  }

  void _flipCube() {
    if (!_isWebViewReady) return;
    _controller.runJavaScript('window.flipCube();');
  }

  void _showAlgorithmCheatSheet() {
    final theme = Theme.of(context);
    //collects all stages that have algorithms
    final algorithmStages = rubiksCourseSteps
        .where(
          (s) =>
              s.type == CourseStepType.solvingStage && s.algorithms.isNotEmpty,
        )
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.45,
          maxChildSize: 0.85,
          expand: false,
          builder: (_, scrollController) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Algorithm Reference',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap any algorithm to watch it on your cube, or read the moves below.',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      itemCount: algorithmStages.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, index) {
                        final step = algorithmStages[index];
                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: theme.dividerColor.withValues(alpha: 0.15),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${step.badge.toUpperCase()} • ${step.title}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF6B63FF),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: step.algorithms.map((alg) {
                                  return ActionChip(
                                    avatar: const Icon(
                                      Icons.play_arrow_rounded,
                                      size: 18,
                                      color: Color(0xFF6B63FF),
                                    ),
                                    label: Text(
                                      alg,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontFamily: 'monospace',
                                      ),
                                    ),
                                    onPressed: () {
                                      Navigator.pop(ctx);
                                      _playDemoAlgorithm(alg);
                                    },
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _loadSavedProgress(); // Load saved stage first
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
            _loadStepIntoCube(_currentStepIndex);
          },
        ),
      )
      ..loadFlutterAsset('assets/cube/index.html');
  }

  Future<void> _loadSavedProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final savedStep = prefs.getInt(_progressKey) ?? 0;
    final isCompleted = prefs.getBool(_completedKey) ?? false;
    final clampedStep = savedStep.clamp(0, rubiksCourseSteps.length - 1);

    if (!mounted) return;
    setState(() {
      _highestUnlockedStep = clampedStep;
      _isCourseCompleted = isCompleted;
      _currentStepIndex = clampedStep;
      _isStepCompleted =
          rubiksCourseSteps[clampedStep].type == CourseStepType.demoTutorial || 
          clampedStep < _highestUnlockedStep || _isCourseCompleted;
    });

    if (_isWebViewReady) {
      _loadStepIntoCube(clampedStep);
    }
  }

  Future<void> _saveUnlockedStep(int stepIndex) async {
    if (stepIndex <= _highestUnlockedStep) return;
    _highestUnlockedStep = stepIndex;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_progressKey, stepIndex);
    await ProgressService.instance.recordPracticeActivity();
  }

  void _handleCubeEvent(String event) {
    if (!mounted) return;

    if (event == 'CAMERA_ORBITED' &&
        _currentStep.type == CourseStepType.orbitTutorial) {
      setState(() => _isStepCompleted = true);
    } else if (event.startsWith('TURN_MADE:')) {
      final turns = int.tryParse(event.split(':')[1]) ?? 0;
      setState(() {
        _turnsInCurrentStep = turns;
        if (_currentStep.type == CourseStepType.turnTutorial && turns >= 3) {
          _isStepCompleted = true;
        }
      });
    } else if (event.startsWith('STAGE_COMPLETE:')) {
      final completedStage = int.tryParse(event.split(':')[1]) ?? -1;
      if (_currentStep.type == CourseStepType.solvingStage &&
          completedStage == _currentStep.jsStageId) {
        setState(() => _isStepCompleted = true);
      }
    }
  }

  void _loadStepIntoCube(int index) {
    if (_isTransitioning) return;

    final step = rubiksCourseSteps[index];
    final alreadyCompleted = index < _highestUnlockedStep || _isCourseCompleted;

    setState(() {
      _isTransitioning = true;
      _currentStepIndex = index;
      _turnsInCurrentStep = 0;
      // Demo tutorial unlocks immediately so user can advance whenever ready
      _isStepCompleted =
          step.type == CourseStepType.demoTutorial || alreadyCompleted;
    });

    if (_isWebViewReady) {
      _controller.runJavaScript('window.setStage(${step.jsStageId}, true);');
    }

    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) {
        setState(() => _isTransitioning = false);
      }
    });
  }

  void _resetCurrentStage() {
    if (!_isWebViewReady) return;
    final alreadyCompleted = _currentStepIndex < _highestUnlockedStep || _isCourseCompleted;

    setState(() {
      _turnsInCurrentStep = 0;
      _isStepCompleted =
          _currentStep.type == CourseStepType.demoTutorial || alreadyCompleted;
    });
    _controller.runJavaScript(
      'window.setStage(${_currentStep.jsStageId}, true);',
    );
  }

  void _playDemoAlgorithm(String alg) {
    if (!_isWebViewReady) return;
    // Escape single quotes like R' so JS string doesn't break
    final safeAlg = alg.replaceAll("'", "\\'");
    _controller.runJavaScript("window.playAlgorithm('$safeAlg');");
  }

  Future<void> _goToNextStep() async {
    if (_currentStepIndex < rubiksCourseSteps.length - 1) {
      final nextIndex = _currentStepIndex + 1;
      await _saveUnlockedStep(nextIndex);
      _loadStepIntoCube(nextIndex);
    } else {
      await ProgressService.instance.recordPracticeActivity();
      if (_isCourseCompleted) {
        Navigator.pop(context, true);
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_completedKey, true);
      if (mounted) {
        setState(() => _isCourseCompleted = true);
      }

      if (!mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Course Complete! 🎉'),
          content: const Text(
            "You solved all 8 stages of the Rubik's Cube! Would you like to leave a review?",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(
                  context,
                  true,
                ); // Returns true to refresh HomeView
              },
              child: const Text('Back to Courses'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF6B63FF),
              ),
              onPressed: () async {
                Navigator.pop(ctx);
                final didSubmit = await showCourseReviewSheet(
                  context,
                  courseId: '2',
                  courseTitle: 'Solving a Rubix Cube',
                );
                if (!mounted) return;
                if (didSubmit) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Thanks for your review!'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
                Navigator.pop(context, true);
              },
              child: const Text('Leave a Review'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cubeBg = isDark ? const Color(0xFF121218) : const Color(0xFFF4F5F8);
    final progress = (_currentStepIndex + 1) / rubiksCourseSteps.length;

    return Scaffold(
      backgroundColor: cubeBg,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Solve a Rubik's Cube",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 5,
                backgroundColor: colorScheme.surfaceContainerHighest,
                color: const Color(0xFF6B63FF),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _resetCurrentStage,
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Reset Stage',
          ),
        ],
      ),
      body: Column(
        children: [
          // TOP HALF: Interactive 3D Cube
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                WebViewWidget(controller: _controller),
                if (_currentStep.type == CourseStepType.turnTutorial &&
                    !_isStepCompleted)
                  Positioned(
                    top: 12,
                    right: 16,
                    child: Chip(
                      label: Text('Turns: $_turnsInCurrentStep / 3'),
                      backgroundColor: colorScheme.surface,
                    ),
                  ),
              ],
            ),
          ),

          // BOTTOM HALF: Lesson Card & Locked Next Button
          Expanded(
            flex: 4,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stage Badge + Status Pill
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _currentStep.badge,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF6B63FF),
                            letterSpacing: 1.0,
                          ),
                        ),
                        if (_isStepCompleted)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  size: 16,
                                  color: Colors.green,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Complete!',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Stage Title
                    Text(
                      _currentStep.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Instructions + Optional Tappable Algorithm Pills
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _currentStep.description,
                              style: TextStyle(
                                fontSize: 14.5,
                                height: 1.4,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (_currentStep.algorithms.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  ..._currentStep.algorithms.map((alg) {
                                    return ActionChip(
                                      avatar: const Icon(
                                        Icons.play_arrow_rounded,
                                        size: 18,
                                        color: Color(0xFF6B63FF),
                                      ),
                                      label: Text(
                                        alg,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontFamily: 'monospace',
                                        ),
                                      ),
                                      onPressed: () => _playDemoAlgorithm(alg),
                                    );
                                  }),
                                  ActionChip(
                                    avatar: const Icon(
                                      Icons.speed_rounded,
                                      size: 16,
                                      color: Color(0xFF6B63FF),
                                    ),
                                    label: Text(
                                      '${_currentSpeed}x',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    tooltip: 'Change animation speed',
                                    onPressed: _cyclePlaybackSpeed,
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (_currentStep.jsStageId == 8) ...[
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          ActionChip(
                            avatar: const Icon(
                              Icons.swap_vert_rounded,
                              size: 18,
                              color: Color(0xFF6B63FF),
                            ),
                            label: const Text(
                              'Flip Cube',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            onPressed: _flipCube,
                          ),
                          ActionChip(
                            avatar: const Icon(
                              Icons.menu_book_rounded,
                              size: 18,
                              color: Color(0xFF6B63FF),
                            ),
                            label: const Text(
                              'Algorithms',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                            onPressed: _showAlgorithmCheatSheet,
                          ),
                          ActionChip(
                            avatar: const Icon(
                              Icons.speed_rounded,
                              size: 16,
                              color: Color(0xFF6B63FF),
                            ),
                            label: Text(
                              '${_currentSpeed}x',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            tooltip: 'Change animation speed',
                            onPressed: _cyclePlaybackSpeed,
                          ),
                        ],
                      ),
                    ],
                    // Bottom Navigation Row (Previous + Locked/Unlocked Next)
                    Row(
                      children: [
                        if (_currentStepIndex > 0) ...[
                          IconButton.outlined(
                            onPressed: _isTransitioning
                              ? null
                              : () => _loadStepIntoCube(_currentStepIndex - 1),
                            icon: const Icon(Icons.arrow_back_rounded),
                            tooltip: 'Previous Step',
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: SizedBox(
                            height: 50,
                            child: FilledButton.icon(
                              onPressed: (_isStepCompleted && !_isTransitioning)
                                  ? _goToNextStep
                                  : null,
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF6B63FF),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              icon: Icon(
                                _isStepCompleted
                                    ? Icons.arrow_forward_rounded
                                    : Icons.lock_outline_rounded,
                              ),
                              label: Text(
                                _isStepCompleted
                                    ? (_currentStepIndex ==
                                              rubiksCourseSteps.length - 1
                                          ? 'Finish Course'
                                          : 'Next Stage')
                                    : 'Complete Stage to Unlock',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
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
