import 'package:flutter/material.dart';

class ResultScreen extends StatelessWidget {
  final int score;
  final int total;
  final String quizTitle;

  const ResultScreen({
    super.key,
    required this.score,
    required this.total,
    required this.quizTitle,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = total > 0 ? (score / total) * 100 : 0;
    String message;
    if (percentage >= 80) {
      message = 'Excellent!';
    } else if (percentage >= 60) {
      message = 'Good job!';
    } else if (percentage >= 40) {
      message = 'Keep practicing.';
    } else {
      message = 'Better luck next time.';
    }

    return Scaffold(
      appBar: AppBar(title: Text('$quizTitle - Result')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.quiz, size: 80, color: Colors.blue),
              const SizedBox(height: 24),
              Text(
                'Your Score',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                '$score / $total',
                style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                '${percentage.toStringAsFixed(1)}%',
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(height: 24),
              Text(
                message,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 48),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                icon: const Icon(Icons.home),
                label: const Text('Back to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}