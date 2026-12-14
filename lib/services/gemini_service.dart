import 'package:firebase_ai/firebase_ai.dart';

abstract class GeminiService {
  Future<String> askQuestion(String question);
}

class FirebaseGeminiService implements GeminiService {
  final GenerativeModel _model;

  FirebaseGeminiService()
    : _model = FirebaseAI.googleAI().generativeModel(model: 'gemini-2.5-flash');

  @override
  Future<String> askQuestion(String question) async {
    final response = await _model.generateContent([Content.text(question)]);

    return response.text ?? 'No response received.';
  }
}
