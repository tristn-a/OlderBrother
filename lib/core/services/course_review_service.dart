import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../features/courses/course_model.dart';

class FirestoreCourseReview {
  final String id;
  final String userId;
  final String reviewerName;
  final double rating;
  final String comment;
  final DateTime createdAt;
  final bool verifiedCompletion;

  FirestoreCourseReview({
    required this.id,
    required this.userId,
    required this.reviewerName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.verifiedCompletion = true,
  });

  factory FirestoreCourseReview.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    final timestamp = data['createdAt'] as Timestamp?;
    return FirestoreCourseReview(
      id: doc.id,
      userId: data['userId'] ?? doc.id,
      reviewerName: data['reviewerName'] ?? 'Anonymous Learner',
      rating: (data['rating'] as num?)?.toDouble() ?? 5.0,
      comment: data['comment'] ?? '',
      createdAt: timestamp?.toDate() ?? DateTime.now(),
      verifiedCompletion: data['verifiedCompletion'] ?? true,
    );
  }

  String get timeAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inDays >= 365) return '${(diff.inDays / 365).floor()}y ago';
    if (diff.inDays >= 30) return '${(diff.inDays / 30).floor()}mo ago';
    if (diff.inDays >= 1) return '${diff.inDays}d ago';
    if (diff.inHours >= 1) return '${diff.inHours}h ago';
    if (diff.inMinutes >= 1) return '${diff.inMinutes}m ago';
    return 'Just now';
  }

  CourseReview toCourseReview() {
    return CourseReview(
      reviewerName: reviewerName,
      rating: rating,
      comment: comment,
      timeAgo: timeAgo,
      verifiedCompletion: verifiedCompletion,
    );
  }
}

class CourseReviewService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> _reviewsCollection(
    String courseId,
  ) {
    return _db.collection('courses').doc(courseId).collection('reviews');
  }

  Query<Map<String, dynamic>> _orderedReviewsQuery(String courseId) {
    return _reviewsCollection(courseId).orderBy('createdAt', descending: true);
  }

  Stream<List<FirestoreCourseReview>> streamLatestReviews(String courseId) {
    return _orderedReviewsQuery(courseId)
        .limit(3)
        .snapshots()
        .map((snap) => snap.docs.map(FirestoreCourseReview.fromDoc).toList());
  }

  Stream<List<FirestoreCourseReview>> streamAllReviews(String courseId) {
    return _orderedReviewsQuery(courseId).snapshots().map(
      (snap) => snap.docs.map(FirestoreCourseReview.fromDoc).toList(),
    );
  }

  Future<void> submitReview({
    required String courseId,
    required double rating,
    required String comment,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('You must be logged in to leave a review.');
    }

    String displayName = user.displayName ?? 'Learner';
    final userDoc = await _db.collection('users').doc(user.uid).get();
    final savedUsername = userDoc.data()?['username'];
    if (userDoc.exists && savedUsername != null) {
      displayName = savedUsername;
    }

    await _reviewsCollection(courseId).doc(user.uid).set({
      'userId': user.uid,
      'reviewerName': displayName,
      'rating': rating,
      'comment': comment.trim(),
      'verifiedCompletion': true,
      'createdAt': FieldValue.serverTimestamp(),
    });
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

  commentController.dispose();
  return submitted;
}
