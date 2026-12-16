import 'package:flutter/material.dart';
import '../../core/services/course_review_service.dart';
import 'course_model.dart';
import 'course_review_card.dart';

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
  int? _selectedStarFilter;

  List<FirestoreCourseReview> _applySortAndFilter(
    List<FirestoreCourseReview> rawList,
  ) {
    final filtered = rawList.where((review) {
      if (_selectedStarFilter == null) return true;
      return review.rating.round() == _selectedStarFilter;
    }).toList();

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
    return switch (option) {
      ReviewSortOption.newest => 'Newest First',
      ReviewSortOption.oldest => 'Oldest First',
      ReviewSortOption.highestRated => 'Highest Rated',
      ReviewSortOption.lowestRated => 'Lowest Rated',
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.course.title} Reviews'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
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
                  color: colorScheme.surfaceContainerHighest,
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
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
                  ],
                ),
              ),
            ),
          ),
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
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  itemCount: displayedReviews.length,
                  itemBuilder: (context, index) {
                    return CourseReviewCard(
                      review: displayedReviews[index].toCourseReview(),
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
    return ChoiceChip(
      label: Text(label),
      selected: _selectedStarFilter == starValue,
      onSelected: (_) => setState(() => _selectedStarFilter = starValue),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}
