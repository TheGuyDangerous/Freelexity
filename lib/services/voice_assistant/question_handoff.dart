import 'package:shared_preferences/shared_preferences.dart';

class QuestionHandoff {
  static const String _questionKey = 'assistantQuestion';
  static const String _savedAtKey = 'assistantQuestionSavedAt';
  static const Duration _maxAge = Duration(minutes: 10);

  const QuestionHandoff();

  Future<void> save(String question) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_savedAtKey, DateTime.now().millisecondsSinceEpoch);
    await prefs.setString(_questionKey, question);
  }

  Future<String?> take() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final question = prefs.getString(_questionKey);
    if (question == null) return null;
    final savedAt = prefs.getInt(_savedAtKey) ?? 0;
    await prefs.remove(_questionKey);
    await prefs.remove(_savedAtKey);
    final age = DateTime.now().difference(
      DateTime.fromMillisecondsSinceEpoch(savedAt),
    );
    return age > _maxAge ? null : question;
  }
}
