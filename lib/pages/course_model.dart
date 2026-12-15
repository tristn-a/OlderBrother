import 'package:flutter/material.dart';
import 'rubiks_course_page.dart';

enum Difficulty { beginner, intermediate, advanced }

class CourseReview {
  final String reviewerName;
  final double rating;
  final String comment;
  final String timeAgo;
  final bool verifiedCompletion;

  const CourseReview({
    required this.reviewerName,
    required this.rating,
    required this.comment,
    required this.timeAgo,
    this.verifiedCompletion = true,
  });
}

class Course {
  final String id;
  final String title;
  final String category;
  final String description;
  final List<String> whatYouWillLearn;
  final double rating;
  final int reviewCount;
  final int durationMinutes;
  final Difficulty difficulty;
  final Color accentColor;
  final IconData icon;
  final List<CourseReview> reviews;
  final WidgetBuilder? destinationBuilder;

  const Course({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.whatYouWillLearn,
    required this.rating,
    required this.reviewCount,
    required this.durationMinutes,
    required this.difficulty,
    required this.accentColor,
    required this.icon,
    this.reviews = const [],
    this.destinationBuilder,
  });

  bool get isAvailable => destinationBuilder != null;

  String get difficultyLabel {
    switch (difficulty) {
      case Difficulty.beginner:
        return 'Beginner';
      case Difficulty.intermediate:
        return 'Intermediate';
      case Difficulty.advanced:
        return 'Advanced';
    }
  }
}

//This is mock data to use until something is setup.

final List<Course> mockCourses = [
  Course(
    id: '1',
    title: 'Car Maintenance Basics',
    category: 'Life Skills',
    description: "",
    whatYouWillLearn: [
      "How to safely jump-start a dead battery",
      "Checking engine oil, coolant, and tyre pressure",
      "Step by step flat tyre replacement",
    ],
    rating: 4.9,
    reviewCount: 142,
    durationMinutes: 15,
    difficulty: Difficulty.beginner,
    accentColor: Colors.blue,
    icon: Icons.directions_car_rounded,
    reviews: const [
      CourseReview(
        reviewerName: 'placeholder',
        rating: 5.0,
        comment: 'great course',
        timeAgo: '2 weeks ago',
      ),
      CourseReview(reviewerName: 'placeholder', rating: 5.0, comment: 'bestest course ever', timeAgo: '21 seconds ago'),
    ],
  ),
    Course(
    id: '2',
    title: 'Solving a Rubix Cube',
    category: 'Puzzles',
    description:
        'Master the classic 3x3 cube from scratch using an interactive 3D cube and an easy-to-follow 8-stage layer-by-layer method—no memorising dozens of algorithms required.',
    whatYouWillLearn: [
      'Understanding cube notation and piece movement',
      'Building the White Cross and First Two Layers',
      'Orienting and permuting the final yellow layer',
    ],
    rating: 5.0,
    reviewCount: 318,
    durationMinutes: 25,
    difficulty: Difficulty.intermediate,
    accentColor: Colors.green,
    icon: Icons.view_in_ar_rounded,
    destinationBuilder: (context) => const RubiksCoursePage(),
    reviews: const [
      CourseReview(
        reviewerName: 'Jordan K.',
        rating: 5.0,
        comment: 'Solved my first cube in under an hour! The interactive stages make it click immediately.',
        timeAgo: '3 days ago',
      ),
      CourseReview(
        reviewerName: 'Samira P.',
        rating: 5.0,
        comment: 'Best explanation of the final layer algorithms I have ever seen.',
        timeAgo: '5 days ago',
      ),
      CourseReview(
        reviewerName: 'Noah W.',
        rating: 5.0,
        comment: 'The 3D cube preview helped me see where pieces go without getting lost.',
        timeAgo: '2 weeks ago',
      ),
    ],
  ),
  Course(
    id: '3',
    title: 'How to do a front flip',
    category: 'Sports',
    description:
        'Break down the mechanics of a clean forward tuck flip safely, from punch-takeoff drills and air awareness to spotting your landing.',
    whatYouWillLearn: [
      'Safe ground and mat progression drills',
      'Generating height with proper arm swing and block',
      'Tight tuck mechanics and landing absorption',
    ],
    rating: 4.8,
    reviewCount: 89,
    durationMinutes: 30,
    difficulty: Difficulty.advanced,
    accentColor: Colors.purple,
    icon: Icons.trending_up_rounded,
    reviews: const [
      CourseReview(
        reviewerName: 'Alex D.',
        rating: 4.8,
        comment: 'The blocking drill fixed my low height right away.',
        timeAgo: '4 days ago',
      ),
    ],
  ),
  Course(
    id: '4',
    title: 'How to do a back flip',
    category: 'Sports',
    description:
        'Overcome fear of going backwards with progressive drills that build confidence, vertical set height, and safe rotation control.',
    whatYouWillLearn: [
      'Macaco and backward roll confidence progressions',
      'Setting straight up instead of throwing your head back',
      'Spotting the ground for clean landings',
    ],
    rating: 4.5,
    reviewCount: 64,
    durationMinutes: 30,
    difficulty: Difficulty.advanced,
    accentColor: Colors.orange,
    icon: Icons.fitness_center_rounded,
    reviews: const [
      CourseReview(
        reviewerName: 'Chris M.',
        rating: 4.5,
        comment: 'Great breakdown on how not to undercut your jump.',
        timeAgo: '1 week ago',
      ),
    ],
  ),
  Course(
    id: '5',
    title: 'Building a Home Budget',
    category: 'Finance',
    description:
        'Take control of where every dollar goes using a simple, stress-free monthly framework that covers bills, savings, and guilt-free spending.',
    whatYouWillLearn: [
      'Setting up the 50/30/20 spending buckets',
      'Automating bills and emergency fund transfers',
      'Tracking variable expenses without burnout',
    ],
    rating: 4.2,
    reviewCount: 110,
    durationMinutes: 20,
    difficulty: Difficulty.beginner,
    accentColor: Colors.teal,
    icon: Icons.pie_chart_rounded,
    reviews: const [
      CourseReview(
        reviewerName: 'Elena G.',
        rating: 4.4,
        comment: 'Practical and easy to set up in a single afternoon.',
        timeAgo: '6 days ago',
      ),
    ],
  ),
  Course(
    id: '6',
    title: 'Investing & Index Funds',
    category: 'Finance',
    description:
        'Cut through financial jargon and understand how broad-market index funds, compound growth, and long-term consistency build real wealth.',
    whatYouWillLearn: [
      'How index funds work compared to individual stock picking',
      'Understanding expense ratios and compound returns',
      'Building a simple, automated long-term strategy',
    ],
    rating: 4.9,
    reviewCount: 205,
    durationMinutes: 55,
    difficulty: Difficulty.advanced,
    accentColor: Colors.indigo,
    icon: Icons.show_chart_rounded,
    reviews: const [
      CourseReview(
        reviewerName: 'David H.',
        rating: 5.0,
        comment: 'Explains compound interest and fees better than most finance books.',
        timeAgo: '3 days ago',
      ),
    ],
  ),
];