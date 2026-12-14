import 'package:flutter/material.dart';

import '../services/gemini_service.dart';

class GeminiPage extends StatefulWidget {
  final GeminiService? geminiService;

  const GeminiPage({super.key, this.geminiService});

  @override
  State<GeminiPage> createState() => _GeminiPageState();
}

class _GeminiPageState extends State<GeminiPage> {
  final _questionController = TextEditingController();
  GeminiService get _geminiService =>
      widget.geminiService ?? FirebaseGeminiService();
  String _answer = '';
  bool _isLoading = false;

  Future<void> _askGemini() async {
    final question = _questionController.text.trim();

    if (question.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a question.')));
      return;
    }

    setState(() {
      _isLoading = true;
      _answer = '';
    });

    try {
      final result = await _geminiService.askQuestion(question);

      if (!mounted) return;

      setState(() {
        _answer = result;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _answer = 'Unable to get a response. Please try again.\n$e';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gemini AI Assistant')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(Icons.smart_toy, size: 70, color: Colors.teal),
            const SizedBox(height: 12),
            const Text(
              'Hotel AI Assistant',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Ask Gemini anything about hotel reservations.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            TextField(
              controller: _questionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Enter your question',
                hintText: 'Example: What room is suitable for two guests?',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.question_answer),
              ),
            ),

            const SizedBox(height: 16),

            FilledButton.icon(
              onPressed: _isLoading ? null : _askGemini,
              icon: const Icon(Icons.send),
              label: const Text('Ask Gemini'),
            ),

            const SizedBox(height: 24),

            if (_isLoading)
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('Gemini is thinking...'),
                  ],
                ),
              ),

            if (_answer.isNotEmpty)
              Card(
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.auto_awesome, color: Colors.teal),
                          SizedBox(width: 8),
                          Text(
                            'Gemini Response',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Text(_answer, style: const TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
