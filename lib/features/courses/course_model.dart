import 'package:flutter/material.dart';
import 'rubiks_cube/rubiks_course_page.dart';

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
  final String? completedPrefKey;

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
    this.completedPrefKey,
  });

  bool get isAvailable => destinationBuilder != null;

  String get difficultyLabel => switch (difficulty) {
    Difficulty.beginner => 'Beginner',
    Difficulty.intermediate => 'Intermediate',
    Difficulty.advanced => 'Advanced',
  };
}

// Mock catalog used until courses are fetched remotely.
final List<Course> mockCourses = [
  Course(
    id: '1',
    title: 'Car Maintenance Basics',
    category: 'Life Skills',
    description:
        'Learn essential roadside and under the hood checks every driver should know, from jump starting a dead battery to changing a flat tyre safely.',
    whatYouWillLearn: [
      'How to safely jump start a dead battery',
      'Checking engine oil, coolant, and tyre pressure',
      'Step by step flat tyre replacement',
    ],
    rating: 4.9,
    reviewCount: 142,
    durationMinutes: 15,
    difficulty: Difficulty.beginner,
    accentColor: Colors.blue,
    icon: Icons.directions_car_rounded,
  ),
  Course(
    id: '2',
    title: 'Solving a Rubix Cube',
    category: 'Puzzles',
    description:
        'Master the classic 3x3 cube from scratch using an interactive 3D cube and an easy to follow 8 stage layer by layer method, no memorising dozens of algorithms required.',
    whatYouWillLearn: [
      'Understanding cube notations',
      'Basic cube piece movements',
      'Different basic algorithms',
      'Solving the Rubiks cube broken down by stages',
    ],
    rating: 5.0,
    reviewCount: 318,
    durationMinutes: 25,
    difficulty: Difficulty.intermediate,
    accentColor: Colors.green,
    icon: Icons.view_in_ar_rounded,
    destinationBuilder: (context) => const RubiksCoursePage(),
    completedPrefKey: 'rubiks_course_completed',
  ),
  Course(
    id: '3',
    title: 'Learning a Front Flip',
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
  ),
  Course(
    id: '4',
    title: 'Learning a Back Flip',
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
  ),
  Course(
    id: '6',
    title: 'Skateboarding Basics',
    category: 'Sport',
    description:
        'Learn the basics of skateboarding through a broken down learning process which encourages people of all skill learns to understand the process.',
    whatYouWillLearn: [
      'Foot positioning',
      'Traveling',
      'Intermediate movements like an ollie',
    ],
    rating: 4.9,
    reviewCount: 205,
    durationMinutes: 55,
    difficulty: Difficulty.beginner,
    accentColor: Colors.indigo,
    icon: Icons.skateboarding_rounded,
  ),
  Course(
    id: '7',
    title: 'Simple Butterfly Knife Tricks',
    category: 'Sport',
    description:
        'Learn the basics of handling a Butterfly knife...',
    whatYouWillLearn: [
      'Safety Aspects',
      'Trick 1...',
      'Trick 2...',
    ],
    rating: 4.7,
    reviewCount: 205,
    durationMinutes: 30,
    difficulty: Difficulty.intermediate,
    accentColor: Colors.indigo,
    icon: Icons.front_hand_rounded,
  ),
  Course(
    id: '8',
    title: 'Card shuffling',
    category: 'Party Tricks',
    description:
        'Learn multiple card shuffling tricks that are sure to impress on watchers...',
    whatYouWillLearn: [
      'Trick 1...',
      'Trick 2...',
      'Trick 3...',
    ],
    rating: 4.8,
    reviewCount: 205,
    durationMinutes: 20,
    difficulty: Difficulty.beginner,
    accentColor: Colors.indigo,
    icon: Icons.front_hand_rounded,
  ),
  Course(
    id: '9',
    title: 'Juggling',
    category: 'Party Tricks',
    description:
        'Learn the basics of Juggling broken into parts to ensure confidence in movements as you progress to more and more balls!',
    whatYouWillLearn: [
      'Getting comfortable with hands movements',
      'Handling juggling balls one at a time',
      'Trick 3...',
    ],
    rating: 4.9,
    reviewCount: 205,
    durationMinutes: 30,
    difficulty: Difficulty.beginner,
    accentColor: Colors.indigo,
    icon: Icons.front_hand_rounded,
  ),
  Course(
    id: '10',
    title: 'Pen Spinning',
    category: 'Party Tricks',
    description:
        'Learn how to spin a pen around your thumb',
    whatYouWillLearn: [
      'Getting comfortable with hands movements',
      'Trick 2...',
      'Trick 3...',
    ],
    rating: 4.9,
    reviewCount: 205,
    durationMinutes: 30,
    difficulty: Difficulty.beginner,
    accentColor: Colors.indigo,
    icon: Icons.front_hand_rounded,
  ),
  Course(
    id: '11',
    title: 'Rolling a Coin Across Your Knuckles',
    category: 'Party Tricks',
    description:
        'Learn how to roll coins over your knuckles',
    whatYouWillLearn: [
      'Getting comfortable with hands movements',
      'Trick 2...',
      'Trick 3...',
    ],
    rating: 4.9,
    reviewCount: 205,
    durationMinutes: 40,
    difficulty: Difficulty.beginner,
    accentColor: Colors.indigo,
    icon: Icons.front_hand_rounded,
  ),
];
