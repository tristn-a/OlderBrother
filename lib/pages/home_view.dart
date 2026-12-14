import 'package:flutter/material.dart';
import 'course_model.dart';
import 'rubiks_course_page.dart';

enum SortOption {
  highestRated,
  lowestRated,
  shortest,
  longest,
  easiestFirst,
  hardestFirst,
}

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  Difficulty? _selectedDifficulty; // null = All
  SortOption _currentSort = SortOption.highestRated;
  bool _isTwoColumns = false; // false = 1 full-width card, true = 2 side-by-side

  // Computes the filtered and sorted list dynamically
  List<Course> get _filteredCourses {
    List<Course> list = mockCourses.where((course) {
      if (_selectedDifficulty != null && course.difficulty != _selectedDifficulty) {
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
        return 'Beginner Friendly';
      case SortOption.hardestFirst:
        return 'Hardest First';
    }
  }

  @override
  Widget build(BuildContext context) {
    final courses = _filteredCourses;

    return Column(
      children: [
        // 1. FILTER & CONTROLS BAR
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              // Sort Dropdown Menu
              Expanded(
                child: PopupMenuButton<SortOption>(
                  initialValue: _currentSort,
                  onSelected: (SortOption selected) {
                    setState(() => _currentSort = selected);
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  itemBuilder: (context) => SortOption.values.map((option) {
                    return PopupMenuItem(
                      value: option,
                      child: Row(
                        children: [
                          Icon(
                            _currentSort == option
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            size: 18,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Text(_getSortLabel(option)),
                        ],
                      ),
                    );
                  }).toList(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.sort_rounded, size: 18),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            _getSortLabel(_currentSort),
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // 1-Column / 2-Column Layout Toggle Button
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: IconButton(
                  onPressed: () {
                    setState(() => _isTwoColumns = !_isTwoColumns);
                  },
                  tooltip: _isTwoColumns ? 'Single Column View' : 'Grid View',
                  icon: Icon(
                    _isTwoColumns
                        ? Icons.view_agenda_outlined
                        : Icons.grid_view_rounded,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
        ),

        // 2. DIFFICULTY FILTER CHIPS
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _buildFilterChip('All', null),
              const SizedBox(width: 8),
              _buildFilterChip('Beginner', Difficulty.beginner),
              const SizedBox(width: 8),
              _buildFilterChip('Intermediate', Difficulty.intermediate),
              const SizedBox(width: 8),
              _buildFilterChip('Advanced', Difficulty.advanced),
            ],
          ),
        ),

        // 3. COURSE LIST / GRID
        Expanded(
          child: courses.isEmpty
              ? const Center(child: Text('No courses match your filters.'))
              : GridView.builder(
                  // Extra bottom padding (100) so the floating nav bar doesn't cover the last card
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _isTwoColumns ? 2 : 1,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    // Adjusts card proportions cleanly between 1-col and 2-col modes
                    childAspectRatio: _isTwoColumns ? 0.82 : 2.35,
                  ),
                  itemCount: courses.length,
                  itemBuilder: (context, index) {
                    final course = courses[index];
                    return _CourseCard(
                      course: course,
                      isCompact: _isTwoColumns,
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, Difficulty? difficulty) {
    final isSelected = _selectedDifficulty == difficulty;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        setState(() => _selectedDifficulty = difficulty);
      },
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}

class _CourseCard extends StatelessWidget {
  final Course course;
  final bool isCompact;

  const _CourseCard({
    required this.course,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (course.id == '2') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const RubiksCoursePage(),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${course.title} is coming soon!'),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: isCompact ? _buildGridLayout() : _buildListLayout(),
      ),
    );
  }

  // Layout when 1 full-width course is shown
  Widget _buildListLayout() {
    return Row(
      children: [
        Container(
          width: 72,
          height: double.infinity,
          decoration: BoxDecoration(
            color: course.accentColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(course.icon, color: course.accentColor, size: 32),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                course.category.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: course.accentColor,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                course.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              _buildMetaRow(),
            ],
            ),
        ),
      ],
    );
  }
  // Layout when 2 courses are shown side-by-side
  Widget _buildGridLayout() {
    return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 76,
          width: double.infinity,
          decoration: BoxDecoration(
          color: course.accentColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          ),
        child: Icon(course.icon, color: course.accentColor, size: 32),
        ),
        const SizedBox(height: 10),
          Text(
            course.category.toUpperCase(),
              style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: course.accentColor,
              ),
          ),
        const SizedBox(height: 2),
          Text(
            course.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
            _buildMetaRow(),
      ],
    );
  }
  Widget _buildMetaRow() {
    return Row(
    children: [
      const Icon(Icons.star_rounded, size: 15, color: Colors.amber),
      const SizedBox(width: 3),
        Text(
        course.rating.toString(),
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 8),
        Icon(Icons.schedule_rounded, size: 14, color: Colors.grey.shade600),
        const SizedBox(width: 3),
        Text(
        '${course.durationMinutes}m',
        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
        ),
      if (!isCompact) ...[
        const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
            course.difficultyLabel,
            style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
            ),
            ),
          ),
      ],
    ],
   );
  }
}