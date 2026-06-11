import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/quiz.dart';
import '../models/question.dart';

class AddQuestionScreen extends StatefulWidget {
  final int? preselectedQuizId;
  final String? preselectedQuizTitle;

  const AddQuestionScreen({super.key, this.preselectedQuizId, this.preselectedQuizTitle});

  @override
  State<AddQuestionScreen> createState() => _AddQuestionScreenState();
}

class _AddQuestionScreenState extends State<AddQuestionScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Quiz> _quizzes = [];
  int? _selectedQuizId;
  String? _selectedQuizTitle;
  bool _isLoading = true;

  final TextEditingController _questionController = TextEditingController();
  final TextEditingController _option1Controller = TextEditingController();
  final TextEditingController _option2Controller = TextEditingController();
  final TextEditingController _option3Controller = TextEditingController();
  final TextEditingController _option4Controller = TextEditingController();
  String? _selectedAnswer;

  @override
  void initState() {
    super.initState();
    _loadQuizzes();
  }

  @override
  void dispose() {
    _questionController.dispose();
    _option1Controller.dispose();
    _option2Controller.dispose();
    _option3Controller.dispose();
    _option4Controller.dispose();
    super.dispose();
  }

  Future<void> _loadQuizzes() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    final quizzes = await _dbHelper.getQuizzes();
    if (mounted) {
      setState(() {
        _quizzes = quizzes;
        if (widget.preselectedQuizId != null && _quizzes.any((q) => q.id == widget.preselectedQuizId)) {
          _selectedQuizId = widget.preselectedQuizId;
          _selectedQuizTitle = widget.preselectedQuizTitle;
        } else if (_quizzes.isNotEmpty) {
          _selectedQuizId = _quizzes.first.id;
          _selectedQuizTitle = _quizzes.first.title;
        }
        _isLoading = false;
      });
    }
  }

  void _saveQuestion() async {
    if (_selectedQuizId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a quiz')),
      );
      return;
    }
    if (_questionController.text.trim().isEmpty ||
        _option1Controller.text.trim().isEmpty ||
        _option2Controller.text.trim().isEmpty ||
        _option3Controller.text.trim().isEmpty ||
        _option4Controller.text.trim().isEmpty ||
        _selectedAnswer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields and select the correct answer')),
      );
      return;
    }

    final question = Question(
      quizId: _selectedQuizId!,
      question: _questionController.text.trim(),
      option1: _option1Controller.text.trim(),
      option2: _option2Controller.text.trim(),
      option3: _option3Controller.text.trim(),
      option4: _option4Controller.text.trim(),
      answer: _selectedAnswer!,
    );

    await _dbHelper.insertQuestion(question);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Question added successfully')),
    );
    _clearForm();
  }

  void _clearForm() {
    _questionController.clear();
    _option1Controller.clear();
    _option2Controller.clear();
    _option3Controller.clear();
    _option4Controller.clear();
    setState(() {
      _selectedAnswer = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Question')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              DropdownButtonFormField<int>(
                value: _selectedQuizId,
                decoration: const InputDecoration(labelText: 'Select Quiz'),
                items: _quizzes.map((quiz) {
                  return DropdownMenuItem<int>(
                    value: quiz.id,
                    child: Text(quiz.title),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedQuizId = value;
                    _selectedQuizTitle = _quizzes.firstWhere((q) => q.id == value).title;
                  });
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _questionController,
                decoration: const InputDecoration(labelText: 'Question'),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              TextField(controller: _option1Controller, decoration: const InputDecoration(labelText: 'Option 1')),
              TextField(controller: _option2Controller, decoration: const InputDecoration(labelText: 'Option 2')),
              TextField(controller: _option3Controller, decoration: const InputDecoration(labelText: 'Option 3')),
              TextField(controller: _option4Controller, decoration: const InputDecoration(labelText: 'Option 4')),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedAnswer,
                decoration: const InputDecoration(labelText: 'Correct Answer'),
                items: [
                  if (_option1Controller.text.trim().isNotEmpty)
                    DropdownMenuItem(value: _option1Controller.text.trim(), child: Text(_option1Controller.text.trim())),
                  if (_option2Controller.text.trim().isNotEmpty)
                    DropdownMenuItem(value: _option2Controller.text.trim(), child: Text(_option2Controller.text.trim())),
                  if (_option3Controller.text.trim().isNotEmpty)
                    DropdownMenuItem(value: _option3Controller.text.trim(), child: Text(_option3Controller.text.trim())),
                  if (_option4Controller.text.trim().isNotEmpty)
                    DropdownMenuItem(value: _option4Controller.text.trim(), child: Text(_option4Controller.text.trim())),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedAnswer = value;
                  });
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _saveQuestion,
                icon: const Icon(Icons.save),
                label: const Text('Save Question'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}