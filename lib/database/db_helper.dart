import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/quiz.dart';
import '../models/question.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'quiz_app.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE quiz(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE question(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            quizId INTEGER,
            question TEXT,
            option1 TEXT,
            option2 TEXT,
            option3 TEXT,
            option4 TEXT,
            answer TEXT,
            FOREIGN KEY(quizId) REFERENCES quiz(id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  // Quiz operations
  Future<int> insertQuiz(Quiz quiz) async {
    Database db = await database;
    return await db.insert('quiz', quiz.toMap());
  }

  Future<List<Quiz>> getQuizzes() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('quiz');
    return List.generate(maps.length, (i) => Quiz.fromMap(maps[i]));
  }

  Future<int> deleteQuiz(int id) async {
    Database db = await database;
    return await db.delete('quiz', where: 'id = ?', whereArgs: [id]);
  }

  // Question operations
  Future<int> insertQuestion(Question question) async {
    Database db = await database;
    return await db.insert('question', question.toMap());
  }

  Future<List<Question>> getQuestionsForQuiz(int quizId) async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'question',
      where: 'quizId = ?',
      whereArgs: [quizId],
    );
    return List.generate(maps.length, (i) => Question.fromMap(maps[i]));
  }
}