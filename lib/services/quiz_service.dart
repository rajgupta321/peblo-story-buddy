import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/quiz_question.dart';

class QuizService {
  final String assetPath;

  const QuizService({this.assetPath = 'assets/data/quiz_question.json'});

  Future<QuizQuestion> fetchQuestion() async {
    // Simulate small network-like latency so the "revealing" transition
    // (see StoryBuddyProvider) has something realistic to wait on.
    await Future.delayed(const Duration(milliseconds: 250));

    final raw = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return QuizQuestion.fromJson(decoded);
  }
}
