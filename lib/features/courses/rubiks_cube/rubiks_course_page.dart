import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../core/services/course_review_service.dart';
import '../../../core/services/progress_service.dart';
import 'rubiks_course_data.dart';

class RubiksCoursePage extends StatefulWidget {
  const RubiksCoursePage({super.key});

  @override
  State<RubiksCoursePage> createState() => _RubiksCoursePageState();
}

class _RubiksCoursePageState extends State<RubiksCoursePage> {
  static const String _progressKey = 'rubiks_highest_unlocked_step';
  static const String _completedKey = 'rubiks_course_completed';
  static const Color _accentColor = Color(0xFF6B63FF);

  late final WebViewController _controller;
  bool _isWebViewReady = false;
  bool _isTransitioning = false;

  int _currentStepIndex = 0;
  bool _isStepCompleted = false;
  int _turnsInCurrentStep = 0;

  int _highestUnlockedStep = 0;
  bool _isCourseCompleted = false;

  final List<double> _speedOptions = [1.0, 0.5, 0.25];
  int _speedIndex = 0;

  RubiksCourseStep get _currentStep => rubiksCourseSteps[_currentStepIndex];
  double get _currentSpeed => _speedOptions[_speedIndex];

  @override
  void initState() {
    super.initState();
    _loadSavedProgress();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..addJavaScriptChannel(
        'CubeCourseBridge',
        onMessageReceived: (message) => _handleCubeEvent(message.message),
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

  void _runCubeJs(String script) {
    if (_isWebViewReady) {
      _controller.runJavaScript(script);
    }
  }

  void _cyclePlaybackSpeed() {
    setState(() => _speedIndex = (_speedIndex + 1) % _speedOptions.length);
    _runCubeJs('window.setPlaybackSpeed($_currentSpeed);');
  }

  void _flipCube() => _runCubeJs('window.flipCube();');

  void _playDemoAlgorithm(String alg) {
    final safeAlg = alg.replaceAll("'", "\\'");
    _runCubeJs("window.playAlgorithm('$safeAlg');");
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
          clampedStep < _highestUnlockedStep ||
          _isCourseCompleted;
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
      _isStepCompleted =
          step.type == CourseStepType.demoTutorial || alreadyCompleted;
    });

    _runCubeJs('window.setStage(${step.jsStageId}, true);');

    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _isTransitioning = false);
    });
  }

  void _resetCurrentStage() {
    if (!_isWebViewReady) return;
    final alreadyCompleted =
        _currentStepIndex < _highestUnlockedStep || _isCourseCompleted;

    setState(() {
      _turnsInCurrentStep = 0;
      _isStepCompleted =
          _currentStep.type == CourseStepType.demoTutorial || alreadyCompleted;
    });
    _runCubeJs('window.setStage(${_currentStep.jsStageId}, true);');
  }

  Future<void> _goToNextStep() async {
    if (_currentStepIndex < rubiksCourseSteps.length - 1) {
      final nextIndex = _currentStepIndex + 1;
      await _saveUnlockedStep(nextIndex);
      if (!mounted) return;
      _loadStepIntoCube(nextIndex);
      return;
    }

    await ProgressService.instance.recordPracticeActivity();
    if (!mounted) return;
    if (_isCourseCompleted) {
      Navigator.pop(context, true);
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_completedKey, true);
    if (!mounted) return;
    setState(() => _isCourseCompleted = true);

    _showCompletionDialog();
  }

  void _showCompletionDialog() {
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
              Navigator.pop(context, true);
            },
            child: const Text('Back to Courses'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _accentColor),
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

  void _showAlgorithmCheatSheet() {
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
      builder: (ctx) => _AlgorithmCheatSheet(
        stages: algorithmStages,
        onSelectAlgorithm: (alg) {
          Navigator.pop(ctx);
          _playDemoAlgorithm(alg);
        },
      ),
    );
  }

  Widget _buildSpeedChip() {
    return ActionChip(
      avatar: const Icon(Icons.speed_rounded, size: 16, color: _accentColor),
      label: Text(
        '${_currentSpeed}x',
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
      tooltip: 'Change animation speed',
      onPressed: _cyclePlaybackSpeed,
    );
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
                color: _accentColor,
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
          Expanded(
            flex: 4,
            child: _LessonBottomCard(
              step: _currentStep,
              stepIndex: _currentStepIndex,
              totalSteps: rubiksCourseSteps.length,
              isStepCompleted: _isStepCompleted,
              isTransitioning: _isTransitioning,
              speedChip: _buildSpeedChip(),
              onPlayAlgorithm: _playDemoAlgorithm,
              onFlipCube: _flipCube,
              onShowCheatSheet: _showAlgorithmCheatSheet,
              onPrevious: () => _loadStepIntoCube(_currentStepIndex - 1),
              onNext: _goToNextStep,
            ),
          ),
        ],
      ),
    );
  }
}

class _AlgorithmChip extends StatelessWidget {
  final String algorithm;
  final VoidCallback onPressed;
  const _AlgorithmChip({required this.algorithm, required this.onPressed});
  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: const Icon(
        Icons.play_arrow_rounded,
        size: 18,
        color: Color(0xFF6B63FF),
      ),
      label: Text(
        algorithm,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          fontFamily: 'monospace',
        ),
      ),
      onPressed: onPressed,
    );
  }
}

class _LessonBottomCard extends StatelessWidget {
  final RubiksCourseStep step;
  final int stepIndex;
  final int totalSteps;
  final bool isStepCompleted;
  final bool isTransitioning;
  final Widget speedChip;
  final ValueChanged<String> onPlayAlgorithm;
  final VoidCallback onFlipCube;
  final VoidCallback onShowCheatSheet;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  const _LessonBottomCard({
    required this.step,
    required this.stepIndex,
    required this.totalSteps,
    required this.isStepCompleted,
    required this.isTransitioning,
    required this.speedChip,
    required this.onPlayAlgorithm,
    required this.onFlipCube,
    required this.onShowCheatSheet,
    required this.onPrevious,
    required this.onNext,
  });
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isLastStep = stepIndex == totalSteps - 1;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20).copyWith(left: 24, right: 24),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  step.badge,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF6B63FF),
                    letterSpacing: 1.0,
                  ),
                ),
                if (isStepCompleted)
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
            Text(
              step.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      step.description,
                      style: TextStyle(
                        fontSize: 14.5,
                        height: 1.4,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (step.algorithms.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          ...step.algorithms.map(
                            (alg) => _AlgorithmChip(
                              algorithm: alg,
                              onPressed: () => onPlayAlgorithm(alg),
                            ),
                          ),
                          speedChip,
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (step.jsStageId == 8) ...[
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
                    onPressed: onFlipCube,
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
                    onPressed: onShowCheatSheet,
                  ),
                  speedChip,
                ],
              ),
            ],
            Row(
              children: [
                if (stepIndex > 0) ...[
                  IconButton.outlined(
                    onPressed: isTransitioning ? null : onPrevious,
                    icon: const Icon(Icons.arrow_back_rounded),
                    tooltip: 'Previous Step',
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: FilledButton.icon(
                      onPressed: (isStepCompleted && !isTransitioning)
                          ? onNext
                          : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF6B63FF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: Icon(
                        isStepCompleted
                            ? Icons.arrow_forward_rounded
                            : Icons.lock_outline_rounded,
                      ),
                      label: Text(
                        isStepCompleted
                            ? (isLastStep ? 'Finish Course' : 'Next Stage')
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
    );
  }
}

class _AlgorithmCheatSheet extends StatelessWidget {
  final List<RubiksCourseStep> stages;
  final ValueChanged<String> onSelectAlgorithm;
  const _AlgorithmCheatSheet({
    required this.stages,
    required this.onSelectAlgorithm,
  });
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                  itemCount: stages.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (_, index) {
                    final step = stages[index];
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
                            children: step.algorithms
                                .map(
                                  (alg) => _AlgorithmChip(
                                    algorithm: alg,
                                    onPressed: () => onSelectAlgorithm(alg),
                                  ),
                                )
                                .toList(),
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
  }
}
