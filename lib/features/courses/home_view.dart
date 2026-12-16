import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'course_model.dart';
import 'course_overview_page.dart';
import 'home_course_cards.dart';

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

  void _resetFilters() {
    _selectedDifficulty = null;
    _currentSort = SortOption.highestRated;
    _hideCompleted = false;
    _hideComingSoon = false;
  }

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
    return switch (option) {
      SortOption.highestRated => 'Highest Rated',
      SortOption.lowestRated => 'Lowest Rated',
      SortOption.shortest => 'Shortest First',
      SortOption.longest => 'Longest First',
      SortOption.easiestFirst => 'Beginner First',
      SortOption.hardestFirst => 'Hardest First',
    };
  }

  Future<void> _openCourse(Course course) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CourseOverviewPage(course: course)),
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
                            onPressed: () => update(_resetFilters),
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
                onPressed: () => setState(_resetFilters),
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

  @override
  Widget build(BuildContext context) {
    final courses = _filteredCourses;
    final colorScheme = Theme.of(context).colorScheme;
    return Column(
      children: [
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
                    return GridCourseTile(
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
                              child: ExpandedCourseCard(
                                course: course,
                                indexNumber: index + 1,
                                isCompleted: isCompleted,
                                onOpen: () => _openCourse(course),
                                onCollapse: () {
                                  setState(() => _expandedCourseId = null);
                                },
                              ),
                            )
                          : PlaybookCourseRow(
                              course: course,
                              indexNumber: index + 1,
                              isCompleted: isCompleted,
                              onTap: () {
                                setState(() => _expandedCourseId = course.id);
                              },
                            ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
