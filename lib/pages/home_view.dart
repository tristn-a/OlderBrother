import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'course_model.dart';
import 'course_overview_page.dart';

enum SortOption {
  highestRated,
  lowestRated,
  shortest,
  longest,
  easiestFirst,
  hardestFirst,
}

class HomeView extends StatefulWidget {
  final bool onlyCompleted;

  const HomeView({super.key, this.onlyCompleted = false});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  Difficulty? _selectedDifficulty;
  SortOption _currentSort = SortOption.highestRated;
  bool _hideCompleted = false;
  bool _hideComingSoon = false;
  bool _isTwoColumns = false;
  Set<String> _completedCourseIds = {};

  // Rubik's Cube ('2') starts open by default
  String? _expandedCourseId = '2';

  @override
  void initState() {
    super.initState();
    _loadCompletedCourses();
  }

  Future<void> _loadCompletedCourses() async {
    final prefs = await SharedPreferences.getInstance();
    final completed = <String>{};
    for (final course in mockCourses) {
      if (course.completedPrefKey != null &&
          (prefs.getBool(course.completedPrefKey!) ?? false)) {
        completed.add(course.id);
      }
    }
    if (mounted) {
      setState(() => _completedCourseIds = completed);
    }
  }

  bool get _hasActiveFilters =>
      _selectedDifficulty != null ||
      (!widget.onlyCompleted && _hideCompleted) ||
      _hideComingSoon ||
      _currentSort != SortOption.highestRated;

  List<Course> get _filteredCourses {
    final list = mockCourses.where((course) {
      final isCompleted = _completedCourseIds.contains(course.id);

      if (widget.onlyCompleted && !isCompleted) return false;
      if (!widget.onlyCompleted && _hideCompleted && isCompleted) return false;
      if (_hideComingSoon && !course.isAvailable) return false;
      if (_selectedDifficulty != null &&
          course.difficulty != _selectedDifficulty) {
        return false;
      }
      return true;
    }).toList();

    switch (_currentSort) {
      case SortOption.highestRated:
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case SortOption.lowestRated:
        list.sort((a, b) => a.rating.compareTo(b.rating));
      case SortOption.shortest:
        list.sort((a, b) => a.durationMinutes.compareTo(b.durationMinutes));
      case SortOption.longest:
        list.sort((a, b) => b.durationMinutes.compareTo(a.durationMinutes));
      case SortOption.easiestFirst:
        list.sort((a, b) => a.difficulty.index.compareTo(b.difficulty.index));
      case SortOption.hardestFirst:
        list.sort((a, b) => b.difficulty.index.compareTo(a.difficulty.index));
    }

    return list;
  }

  String _getSortLabel(SortOption option) {
    switch (option) {
      case SortOption.highestRated:
        return 'Highest Rated';
      case SortOption.lowestRated:
        return 'Lowest Rated';
      case SortOption.shortest:
        return 'Shortest First';
      case SortOption.longest:
        return 'Longest First';
      case SortOption.easiestFirst:
        return 'Beginner First';
      case SortOption.hardestFirst:
        return 'Hardest First';
    }
  }

  Future<void> _openCourse(Course course) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CourseOverviewPage(course: course),
      ),
    );
    _loadCompletedCourses();
  }

  void _showFilterSheet() {
    final colorScheme = Theme.of(context).colorScheme;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            void update(VoidCallback fn) {
              setSheetState(fn);
              setState(fn);
            }

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 38,
                        height: 4,
                        decoration: BoxDecoration(
                          color: colorScheme.outlineVariant,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Text(
                          'Filter & Sort',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const Spacer(),
                        if (_hasActiveFilters)
                          TextButton(
                            onPressed: () {
                              update(() {
                                _selectedDifficulty = null;
                                _currentSort = SortOption.highestRated;
                                _hideCompleted = false;
                                _hideComingSoon = false;
                              });
                            },
                            child: Text(
                              'Reset',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // 1. VISIBILITY SWITCHES
                    Text(
                      'VISIBILITY',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: colorScheme.outlineVariant),
                      ),
                      child: Column(
                        children: [
                          if (!widget.onlyCompleted) ...[
                            SwitchListTile(
                              title: const Text(
                                'Hide completed courses',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              value: _hideCompleted,
                              activeThumbColor: colorScheme.primary,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              onChanged: (val) =>
                                  update(() => _hideCompleted = val),
                            ),
                            Divider(
                              height: 1,
                              color: colorScheme.outlineVariant,
                            ),
                          ],
                          SwitchListTile(
                            title: const Text(
                              'Hide coming soon',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            value: _hideComingSoon,
                            activeThumbColor: colorScheme.primary,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            onChanged: (val) =>
                                update(() => _hideComingSoon = val),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // 2. DIFFICULTY PILLS
                    Text(
                      'DIFFICULTY',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _sheetPill(
                          label: 'All',
                          selected: _selectedDifficulty == null,
                          colorScheme: colorScheme,
                          onTap: () => update(() => _selectedDifficulty = null),
                        ),
                        ...Difficulty.values.map((diff) {
                          final label =
                              diff.name[0].toUpperCase() +
                              diff.name.substring(1);
                          return _sheetPill(
                            label: label,
                            selected: _selectedDifficulty == diff,
                            colorScheme: colorScheme,
                            onTap: () =>
                                update(() => _selectedDifficulty = diff),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 18),
                    // 3. SORT BY PILLS
                    Text(
                      'SORT BY',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: SortOption.values.map((opt) {
                        return _sheetPill(
                          label: _getSortLabel(opt),
                          selected: _currentSort == opt,
                          colorScheme: colorScheme,
                          onTap: () => update(() => _currentSort = opt),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _sheetPill({
    required String label,
    required bool selected,
    required ColorScheme colorScheme,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected
              ? colorScheme.onSurface
              : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? colorScheme.onSurface
                : colorScheme.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected
                ? colorScheme.surface
                : colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final courses = _filteredCourses;
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        // SINGLE CLEAN HEADER BAR
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
          child: Row(
            children: [
              Text(
                '${courses.length} ${courses.length == 1 ? 'SKILL' : 'SKILLS'}',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              // Single Filter & Sort Trigger Pill
              GestureDetector(
                onTap: _showFilterSheet,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _hasActiveFilters
                          ? colorScheme.primary.withValues(alpha: 0.6)
                          : colorScheme.outlineVariant,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.tune_rounded,
                        size: 16,
                        color: _hasActiveFilters
                            ? colorScheme.primary
                            : colorScheme.onSurface,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        'Filter & Sort',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      if (_hasActiveFilters) ...[
                        const SizedBox(width: 6),
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Compact List / Grid Switcher
              Container(
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                child: IconButton(
                  constraints: const BoxConstraints(
                    minWidth: 40,
                    minHeight: 38,
                  ),
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    setState(() => _isTwoColumns = !_isTwoColumns);
                  },
                  tooltip: _isTwoColumns ? 'Playbook List' : 'Compact Grid',
                  icon: Icon(
                    _isTwoColumns
                        ? Icons.view_stream_rounded
                        : Icons.grid_view_rounded,
                    size: 19,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
        // CONTENT AREA (Single-Open Accordion Playbook OR Compact Grid)
        Expanded(
          child: courses.isEmpty
              ? _buildEmptyState(colorScheme)
              : _isTwoColumns
              ? GridView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.86,
                  ),
                  itemCount: courses.length,
                  itemBuilder: (context, index) {
                    final course = courses[index];
                    return _GridCourseTile(
                      course: course,
                      indexNumber: index + 1,
                      isCompleted: _completedCourseIds.contains(course.id),
                      onTap: () => _openCourse(course),
                    );
                  },
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
                  itemCount: courses.length,
                  itemBuilder: (context, index) {
                    final course = courses[index];
                    final isCompleted = _completedCourseIds.contains(course.id);
                    final isExpanded = _expandedCourseId == course.id;
                    return AnimatedSize(
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.topCenter,
                      child: isExpanded
                          ? Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _ExpandedCourseCard(
                                course: course,
                                indexNumber: index + 1,
                                isCompleted: isCompleted,
                                onOpen: () => _openCourse(course),
                                onCollapse: () {
                                  setState(() => _expandedCourseId = null);
                                },
                              ),
                            )
                          : _PlaybookCourseRow(
                              course: course,
                              indexNumber: index + 1,
                              isCompleted: isCompleted,
                              onTap: () {
                                setState(() {
                                  _expandedCourseId = course.id;
                                });
                              },
                            ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(ColorScheme colorScheme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              widget.onlyCompleted
                  ? Icons.emoji_events_outlined
                  : Icons.filter_list_off_rounded,
              size: 40,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(
              widget.onlyCompleted
                  ? 'No completed skills yet.\nFinish a course to unlock your badge.'
                  : 'No skills match your active filters.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.5,
                height: 1.4,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            if (_hasActiveFilters) ...[
              const SizedBox(height: 14),
              TextButton(
                onPressed: () {
                  setState(() {
                    _selectedDifficulty = null;
                    _currentSort = SortOption.highestRated;
                    _hideCompleted = false;
                    _hideComingSoon = false;
                  });
                },
                child: Text(
                  'Clear Filters',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.primary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TactilePress extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const _TactilePress({required this.child, required this.onTap});
  @override
  State<_TactilePress> createState() => _TactilePressState();
}

class _TactilePressState extends State<_TactilePress> {
  bool _pressed = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.975 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

class _ExpandedCourseCard extends StatelessWidget {
  final Course course;
  final int indexNumber;
  final bool isCompleted;
  final VoidCallback onOpen;
  final VoidCallback onCollapse;

  const _ExpandedCourseCard({
    required this.course,
    required this.indexNumber,
    required this.isCompleted,
    required this.onOpen,
    required this.onCollapse,
  });

  static const Color _sageColor = Color(0xFF15803D);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final numLabel = indexNumber.toString().padLeft(2, '0');
    final badgeColor = isCompleted ? _sageColor : colorScheme.primary;

    return _TactilePress(
      onTap: onOpen,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: colorScheme
              .surface, // Pure white focus card lifts off #F8F9FB canvas
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: badgeColor.withValues(alpha: 0.7),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -18,
              bottom: -22,
              child: Transform.rotate(
                angle: -0.22,
                child: Icon(
                  course.icon,
                  size: 135,
                  color: badgeColor.withValues(alpha: 0.06),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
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
                          color: badgeColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          isCompleted ? 'COMPLETED' : 'FOCUS · SKILL $numLabel',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        course.category.toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: onCollapse,
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            Icons.keyboard_arrow_up_rounded,
                            size: 20,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    course.title,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                      height: 1.15,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    course.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.4,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(
                        Icons.star_rounded,
                        size: 16,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        course.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        Icons.schedule_rounded,
                        size: 15,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${course.durationMinutes} min',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        course.difficultyLabel,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Open',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: colorScheme.onPrimary,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.arrow_outward_rounded,
                              size: 15,
                              color: colorScheme.onPrimary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaybookCourseRow extends StatelessWidget {
  final Course course;
  final int indexNumber;
  final bool isCompleted;
  final VoidCallback onTap;

  const _PlaybookCourseRow({
    required this.course,
    required this.indexNumber,
    required this.isCompleted,
    required this.onTap,
  });

  static const Color _sageColor = Color(0xFF15803D);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final numLabel = indexNumber.toString().padLeft(2, '0');

    return _TactilePress(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          // Slightly recessed tint for closed rows so the active white card stands out
          color: colorScheme.surface.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isCompleted
                ? _sageColor.withValues(alpha: 0.35)
                : colorScheme.outlineVariant,
          ),
        ),
        child: Row(
          children: [
            Text(
              numLabel,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: isCompleted ? _sageColor : colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          course.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                      if (isCompleted) ...[
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: _sageColor,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        course.category,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      _dot(colorScheme.onSurfaceVariant),
                      Text(
                        '${course.durationMinutes}m',
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      _dot(colorScheme.onSurfaceVariant),
                      Text(
                        course.difficultyLabel,
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 20,
              color: colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot(Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Text(
        '·',
        style: TextStyle(fontWeight: FontWeight.bold, color: color),
      ),
    );
  }
}

class _GridCourseTile extends StatelessWidget {
  final Course course;
  final int indexNumber;
  final bool isCompleted;
  final VoidCallback onTap;
  const _GridCourseTile({
    required this.course,
    required this.indexNumber,
    required this.isCompleted,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final numLabel = indexNumber.toString().padLeft(2, '0');
    return _TactilePress(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isCompleted
                ? colorScheme.primary.withValues(alpha: 0.6)
                : colorScheme.outlineVariant,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  numLabel,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: isCompleted
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
                Icon(
                  isCompleted ? Icons.check_circle_rounded : course.icon,
                  size: 20,
                  color: isCompleted
                      ? colorScheme.primary
                      : colorScheme.onSurface,
                ),
              ],
            ),
            const Spacer(),
            Text(
              course.category.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              course.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                height: 1.2,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${course.rating.toStringAsFixed(1)} ★  ·  ${course.durationMinutes}m',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
