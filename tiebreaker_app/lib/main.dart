import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

void main() {
  runApp(const TiebreakerApp());
}

class TiebreakerApp extends StatelessWidget {
  const TiebreakerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tiebreaker App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const TiebreakerHome(),
    );
  }
}

class TiebreakerHome extends StatefulWidget {
  const TiebreakerHome({super.key});

  @override
  State<TiebreakerHome> createState() => _TiebreakerHomeState();
}

class _TiebreakerHomeState extends State<TiebreakerHome> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;
  String _result = "";

  // IMPORTANT: Replace with your actual key from https://aistudio.google.com/
  final String _apiKey = 'AIzaSyAz7T0-3aDSXeHKpNYFAQpF1qRn8iWZg6U';

  Future<void> _analyzeScenario() async {
    if (_controller.text
        .trim()
        .isEmpty) return;

    // Closes the keyboard
    FocusScope.of(context).unfocus();

    setState(() {
      _isLoading = true;
      _result = "";
    });

    try {
      final model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: _apiKey,
      );

      final prompt = '''
      Analyze this decision scenario: "${_controller.text}"
      
      Please provide the following:
      1. A Pros and Cons list for the main options.
      2. A Comparison table.
      3. A full SWOT Analysis (Strengths, Weaknesses, Opportunities, Threats).
      4. A final "Tiebreaker Verdict" explaining which path to take and why.

      Format the output clearly using Markdown. Use bold headings and bullet points.
      ''';

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      setState(() {
        _result = response.text ?? "No analysis generated.";
      });
    } catch (e) {
      setState(() {
        _result =
        "## ⚠️ Error\nFailed to reach AI. Check your API key and connection.\n\n`$e`";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Tiebreaker app'),
        centerTitle: true,
        elevation: 2,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'What is your dilemma?',
                hintText: 'e.g. Which is a better place to visit, Baguio or Tagaytay?',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _analyzeScenario,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme
                      .of(context)
                      .colorScheme
                      .primaryContainer,
                  foregroundColor: Theme
                      .of(context)
                      .colorScheme
                      .onPrimaryContainer,
                ),
                icon: _isLoading
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.psychology_outlined),
                label: Text(
                    _isLoading ? 'AI is analyzing...' : 'Break the Tie'),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  // surfaceContainerHighest is the modern version of surfaceVariant
                  color: Theme
                      .of(context)
                      .colorScheme
                      .surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme
                        .of(context)
                        .colorScheme
                        .outlineVariant,
                  ),
                ),
                child: _result.isEmpty && !_isLoading
                    ? const Center(
                  child: Text("Your SWOT & Verdict will appear here..."),
                )
                    : Markdown(
                  data: _result,
                  selectable: true,
                  padding: const EdgeInsets.all(0),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}