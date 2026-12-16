import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/course_review_service.dart';
import 'course_all_reviews_page.dart';
import 'course_model.dart';
import 'course_review_card.dart';

class CourseOverviewPage extends StatefulWidget {
  final Course course;

  const CourseOverviewPage({super.key, required this.course});

  @override
  State<CourseOverviewPage> createState() => _CourseOverviewPageState();
}

class _CourseOverviewPageState extends State<CourseOverviewPage> {
  bool _isCompleted = false;

  @override
  void initState() {
    super.initState();
    _checkCompletionStatus();
  }

  Future<void> _checkCompletionStatus() async {
    final key = widget.course.completedPrefKey;
    if (key == null) return;
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _isCompleted = prefs.getBool(key) ?? false);
    }
  }

  Future<void> _handleStartCourse(BuildContext context) async {
    if (widget.course.destinationBuilder != null) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: widget.course.destinationBuilder!),
      );
      _checkCompletionStatus();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.course.title} lessons are coming soon!'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _openAllReviews() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CourseAllReviewsPage(course: widget.course),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final course = widget.course;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          course.category,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: StreamBuilder<List<FirestoreCourseReview>>(
        stream: CourseReviewService().streamAllReviews(course.id),
        builder: (context, snapshot) {
          final allReviews = snapshot.data ?? [];
          final int reviewCount = allReviews.length;
          final double averageRating = reviewCount == 0
              ? 0.0
              : allReviews.fold<double>(0.0, (sum, r) => sum + r.rating) /
                    reviewCount;
          final latestThree = allReviews
              .take(3)
              .map((r) => r.toCourseReview())
              .toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CourseHeroCard(
                  course: course,
                  isCompleted: _isCompleted,
                  reviewCount: reviewCount,
                  averageRating: averageRating,
                ),
                const SizedBox(height: 24),
                const Text(
                  'About this course',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  course.description,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                if (course.whatYouWillLearn.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const Text(
                    'What you\'ll learn',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...course.whatYouWillLearn.map(
                    (point) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: colorScheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              point,
                              style: const TextStyle(
                                fontSize: 14.5,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Text(
                      'Recent Reviews',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const Spacer(),
                    if (reviewCount > 0)
                      TextButton(
                        onPressed: _openAllReviews,
                        child: Text(
                          'View All ($reviewCount)',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (latestThree.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: Text(
                      'No reviews yet. Complete this course to leave the first review!',
                      style: TextStyle(
                        fontSize: 14,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  Column(
                    children: [
                      ...latestThree.map(
                        (review) => CourseReviewCard(review: review),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: _openAllReviews,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: BorderSide(color: colorScheme.outlineVariant),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Text(
                            'See All Reviews & Filter',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          height: 58,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: course.isAvailable
                ? [
                    BoxShadow(
                      color: colorScheme.primary.withValues(alpha: 0.45),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: ElevatedButton(
            onPressed: () => _handleStartCourse(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: course.isAvailable
                  ? colorScheme.primary
                  : colorScheme.surfaceContainerHighest,
              foregroundColor: course.isAvailable
                  ? colorScheme.onPrimary
                  : colorScheme.onSurfaceVariant,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
                side: course.isAvailable
                    ? BorderSide.none
                    : BorderSide(color: colorScheme.outlineVariant),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  course.isAvailable
                      ? (_isCompleted
                            ? 'Practice Course Again'
                            : 'Continue to Course')
                      : 'Coming Soon',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (course.isAvailable) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 20),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CourseHeroCard extends StatelessWidget {
  final Course course;
  final bool isCompleted;
  final int reviewCount;
  final double averageRating;
  const _CourseHeroCard({
    required this.course,
    required this.isCompleted,
    required this.reviewCount,
    required this.averageRating,
  });
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final ratingLabel = reviewCount == 0
        ? 'New (0 reviews)'
        : '${averageRating.toStringAsFixed(1)} ($reviewCount ${reviewCount == 1 ? 'review' : 'reviews'})';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isCompleted
              ? colorScheme.primary.withValues(alpha: 0.6)
              : colorScheme.outlineVariant,
          width: isCompleted ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? colorScheme.primary
                      : colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: isCompleted
                      ? null
                      : Border.all(color: colorScheme.outlineVariant, width: 1),
                  boxShadow: isCompleted
                      ? [
                          BoxShadow(
                            color: colorScheme.primary.withValues(alpha: 0.45),
                            blurRadius: 12,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  course.icon,
                  color: isCompleted
                      ? colorScheme.onPrimary
                      : colorScheme.onSurface,
                  size: 28,
                ),
              ),
              const Spacer(),
              if (isCompleted) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: colorScheme.primary.withValues(alpha: 0.4),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 14,
                        color: colorScheme.onPrimary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Completed',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: colorScheme.onPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: colorScheme.outlineVariant,
                    width: 1,
                  ),
                ),
                child: Text(
                  course.difficultyLabel,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            course.title,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              height: 1.2,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: [
              _StatBadge(
                icon: Icons.star_rounded,
                iconColor: reviewCount == 0
                    ? colorScheme.onSurfaceVariant
                    : Colors.amber,
                label: ratingLabel,
              ),
              _StatBadge(
                icon: Icons.schedule_rounded,
                iconColor: colorScheme.primary,
                label: '${course.durationMinutes} mins',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  const _StatBadge({
    required this.icon,
    required this.iconColor,
    required this.label,
  });
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: iconColor),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
