import 'package:firebase_ai/firebase_ai.dart';

// --- Advanced Translation ---

Future<String> performAdvancedTranslation(
    String sourceCode, String sourceLang, String targetLang) async {
  final model = FirebaseAI.instance.generativeModel(model: 'gemini-1.5-flash');
  final prompt =
      'Translate the following $sourceLang code to $targetLang. Only provide the raw code as the output, without any explanation, comments, or markdown formatting like ```.';

  try {
    final response = await model.generateContent([Content.text(prompt), Content.text(sourceCode)]);
    if (response.text != null) {
      String translatedCode = response.text!;
      // Clean up potential markdown code blocks
      translatedCode = translatedCode.replaceAll(RegExp(r'^```[\w\s]*\n|```$'), '');
      return translatedCode.trim();
    } else {
      throw Exception('Translation failed: No response from model.');
    }
  } catch (e) {
    throw Exception('Advanced translation failed: $e');
  }
}
