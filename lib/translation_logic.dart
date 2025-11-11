import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:developer' as developer;

// --- Advanced Translation ---

Future<String> performAdvancedTranslation(
    String sourceCode, String sourceLang, String targetLang) async {

  final url = Uri.parse('https://api.genai.dev/v1/translation');
  final headers = {
    'Content-Type': 'application/json',
    // Add any other necessary headers, like an API key.
    // 'Authorization': 'Bearer YOUR_API_KEY',
  };
  final body = jsonEncode({
    'source_code': sourceCode,
    'source_lang': sourceLang,
    'target_lang': targetLang,
  });

  try {
    final response = await http.post(url, headers: headers, body: body);

    if (response.statusCode == 200) {
      final decodedResponse = jsonDecode(response.body);
      return decodedResponse['translated_code'] ?? '';
    } else {
      developer.log(
        'Translation API request failed with status: ${response.statusCode}',
        name: 'translation_logic',
        error: response.body,
      );
      throw Exception('Failed to translate code. Status: ${response.statusCode}');
    }
  } catch (e) {
    developer.log(
      'An error occurred during translation.',
      name: 'translation_logic',
      error: e,
    );
    throw Exception('Failed to translate code. Error: $e');
  }
}
