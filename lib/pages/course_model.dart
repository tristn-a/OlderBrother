import 'package:flutter/material.dart';

enum Difficulty { beginner, intermediate, advanced }

class Course {
  final String id;
  final String title;
  final String category;
  final double rating;
  final int durationMinutes;
  final Difficulty difficulty;
  final Color accentColor;
  final IconData icon;

  const Course({
    required this.id,
    required this.title,
    required this.category,
    required this.rating,
    required this.durationMinutes,
    required this.difficulty,
    required this.accentColor,
    required this.icon,
  });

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

const List<Course> mockCourses = [
  Course(
    id: '1',
    title: 'Car Maintenance Basics',
    category: 'Life Skills',
    rating: 4.9,
    durationMinutes: 15,
    difficulty: Difficulty.beginner,
    accentColor: Colors.blue,
    icon: Icons.directions_car_rounded,
  ),
  Course(
    id: '2',
    title: 'Solving a Rubix Cube',
    category: 'Puzzles',
    rating: 4.7,
    durationMinutes: 25,
    difficulty: Difficulty.intermediate,
    accentColor: Colors.green,
    icon: Icons.account_balance_wallet_rounded,
  ),
  Course(
    id: '3',
    title: 'How to do a front flip',
    category: 'Sports',
    rating: 4.8,
    durationMinutes: 30,
    difficulty: Difficulty.advanced,
    accentColor: Colors.purple,
    icon: Icons.trending_up_rounded,
  ),
  Course(
    id: '4',
    title: 'How to do a back flip',
    category: 'Sports',
    rating: 4.5,
    durationMinutes: 30,
    difficulty: Difficulty.advanced,
    accentColor: Colors.orange,
    icon: Icons.restaurant_rounded,
  ),
  Course(
    id: '5',
    title: 'Building a Home Budget',
    category: 'Finance',
    rating: 4.2,
    durationMinutes: 20,
    difficulty: Difficulty.beginner,
    accentColor: Colors.teal,
    icon: Icons.pie_chart_rounded,
  ),
  Course(
    id: '6',
    title: 'Investing & Index Funds',
    category: 'Finance',
    rating: 4.9,
    durationMinutes: 55,
    difficulty: Difficulty.advanced,
    accentColor: Colors.indigo,
    icon: Icons.show_chart_rounded,
  ),
];