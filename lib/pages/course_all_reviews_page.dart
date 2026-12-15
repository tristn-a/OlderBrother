import 'package:flutter/material.dart';
import 'course_model.dart';
import 'course_review_service.dart';

enum ReviewSortOption { newest, oldest, highestRated, lowestRated }

class CourseAllReviewsPage extends StatefulWidget {
  final Course course;

  const CourseAllReviewsPage({super.key, required this.course});

  @override
  State<CourseAllReviewsPage> createState() => _CourseAllReviewsPageState();
}

class _CourseAllReviewsPageState extends State<CourseAllReviewsPage> {
  final CourseReviewService _reviewService = CourseReviewService();
  ReviewSortOption _sortOption = ReviewSortOption.newest;
  int? _selectedStarFilter; // null = All stars, 1..5 = specific star rating

  List<FirestoreCourseReview> _applySortAndFilter(
    List<FirestoreCourseReview> rawList,
  ) {
    // 1. Filter by star rating
    var filtered = rawList.where((review) {
      if (_selectedStarFilter == null) return true;
      return review.rating.round() == _selectedStarFilter;
    }).toList();

    // 2. Sort list
    switch (_sortOption) {
      case ReviewSortOption.newest:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case ReviewSortOption.oldest:
        filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      case ReviewSortOption.highestRated:
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
      case ReviewSortOption.lowestRated:
        filtered.sort((a, b) => a.rating.compareTo(b.rating));
    }

    return filtered;
  }

  String _sortLabel(ReviewSortOption option) {
    switch (option) {
      case ReviewSortOption.newest:
        return 'Newest First';
      case ReviewSortOption.oldest:
        return 'Oldest First';
      case ReviewSortOption.highestRated:
        return 'Highest Rated';
      case ReviewSortOption.lowestRated:
        return 'Lowest Rated';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.course.title} Reviews'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // TOP SORT & STAR FILTER BAR
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(
              children: [
                Expanded(
                  child: PopupMenuButton<ReviewSortOption>(
                    initialValue: _sortOption,
                    onSelected: (val) => setState(() => _sortOption = val),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    itemBuilder: (_) => ReviewSortOption.values.map((opt) {
                      return PopupMenuItem(
                        value: opt,
                        child: Row(
                          children: [
                            Icon(
                              _sortOption == opt
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              size: 18,
                              color: const Color(0xFF6B63FF),
                            ),
                            const SizedBox(width: 10),
                            Text(_sortLabel(opt)),
                          ],
                        ),
                      );
                    }).toList(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.sort_rounded, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            _sortLabel(_sortOption),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // STAR RATING FILTER CHIPS
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _starChip('All', null),
                for (int stars = 5; stars >= 1; stars--) ...[
                  const SizedBox(width: 8),
                  _starChip('$stars ★', stars),
                ],
              ],
            ),
          ),

          const Divider(height: 16),

          // LIVE REVIEWS LIST
          Expanded(
            child: StreamBuilder<List<FirestoreCourseReview>>(
              stream: _reviewService.streamAllReviews(widget.course.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final allReviews = snapshot.data ?? [];
                final displayedReviews = _applySortAndFilter(allReviews);

                if (displayedReviews.isEmpty) {
                  return Center(
                    child: Text(
                      allReviews.isEmpty
                          ? 'No reviews yet for this course.'
                          : 'No $_selectedStarFilter-star reviews found.',
                      style: TextStyle(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: displayedReviews.length,
                  itemBuilder: (context, index) {
                    final r = displayedReviews[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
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
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: widget.course.accentColor
                                    .withValues(alpha: 0.15),
                                child: Text(
                                  r.reviewerName.isNotEmpty
                                      ? r.reviewerName[0].toUpperCase()
                                      : '?',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: widget.course.accentColor,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          r.reviewerName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Icon(
                                          Icons.verified_rounded,
                                          size: 14,
                                          color: widget.course.accentColor,
                                        ),
                                        const SizedBox(width: 2),
                                        Text(
                                          'Completed',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: widget.course.accentColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      r.timeAgo,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: theme.colorScheme.onSurface
                                            .withValues(alpha: 0.55),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.amber.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.star_rounded,
                                      size: 14,
                                      color: Colors.amber,
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      r.rating.toStringAsFixed(1),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            r.comment,
                            style: const TextStyle(fontSize: 14, height: 1.4),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _starChip(String label, int? starValue) {
    final selected = _selectedStarFilter == starValue;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _selectedStarFilter = starValue),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}
Future<bool> showCourseReviewSheet(
  BuildContext context, {
  required String courseId,
  required String courseTitle,
}) async {
  double selectedRating = 5.0;
  final commentController = TextEditingController();
  bool isSubmitting = false;
  bool submitted = false;

  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rate $courseTitle',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Congrats on completing the course! Share how it went.',
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final star = index + 1.0;
                    return IconButton(
                      onPressed: () =>
                          setModalState(() => selectedRating = star),
                      icon: Icon(
                        star <= selectedRating
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: Colors.amber,
                        size: 36,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: commentController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Write a short review for future learners...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isSubmitting
                        ? null
                        : () async {
                            if (commentController.text.trim().isEmpty) return;
                            setModalState(() => isSubmitting = true);
                            try {
                              await CourseReviewService().submitReview(
                                courseId: courseId,
                                rating: selectedRating,
                                comment: commentController.text,
                              );
                              submitted = true;
                              if (ctx.mounted) Navigator.pop(ctx);
                            } catch (e) {
                              setModalState(() => isSubmitting = false);
                              if (ctx.mounted) {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  SnackBar(content: Text(e.toString())),
                                );
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6B63FF),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: isSubmitting
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Submit Review',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );

  return submitted;
}
