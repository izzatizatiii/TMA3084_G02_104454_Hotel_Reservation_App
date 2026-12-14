import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/pages/gemini_page.dart';
import 'package:hotel_reservation_app/services/gemini_service.dart';

class FakeGeminiService extends GeminiService {
  String response = 'A double room is suitable for two guests.';
  bool shouldThrow = false;
  String? receivedQuestion;

  @override
  Future<String> askQuestion(String question) async {
    receivedQuestion = question;

    if (shouldThrow) {
      throw Exception('Test error');
    }

    return response;
  }
}

void main() {
  testWidgets('Shows Gemini assistant title and question field', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: GeminiPage(geminiService: FakeGeminiService())),
    );

    expect(find.text('Gemini AI Assistant'), findsOneWidget);
    expect(find.text('Hotel AI Assistant'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Ask Gemini'), findsOneWidget);
  });

  testWidgets('Empty question displays validation message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: GeminiPage(geminiService: FakeGeminiService())),
    );

    await tester.tap(find.text('Ask Gemini'));
    await tester.pump();

    expect(find.text('Please enter a question.'), findsOneWidget);
  });

  testWidgets('Displays Gemini response after asking a question', (
    tester,
  ) async {
    final fakeService = FakeGeminiService();

    await tester.pumpWidget(
      MaterialApp(home: GeminiPage(geminiService: fakeService)),
    );

    await tester.enterText(
      find.byType(TextField),
      'What room is suitable for two guests?',
    );

    await tester.tap(find.text('Ask Gemini'));
    await tester.pumpAndSettle();

    expect(
      fakeService.receivedQuestion,
      'What room is suitable for two guests?',
    );
    expect(
      find.text('A double room is suitable for two guests.'),
      findsOneWidget,
    );
  });

  testWidgets('Displays error message when Gemini request fails', (
    tester,
  ) async {
    final fakeService = FakeGeminiService()..shouldThrow = true;

    await tester.pumpWidget(
      MaterialApp(home: GeminiPage(geminiService: fakeService)),
    );

    await tester.enterText(find.byType(TextField), 'Test question');

    await tester.tap(find.text('Ask Gemini'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Unable to get a response.'), findsOneWidget);
  });
}
