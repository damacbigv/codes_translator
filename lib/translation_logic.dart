
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:developer' as developer;

/// Performs an advanced code translation using a generative AI model.
///
/// This function sends the source code and language pair to a remote API
/// and returns the translated code. It is now used for all platforms.
Future<String> performAdvancedTranslation(
    String code, String sourceLang, String targetLang) async {
  
  // This is the unified API endpoint that works for both web and mobile.
  const String apiUrl = 'https://api.llm7.io/v1/chat/completions';
  
  // The prompt is structured to guide the AI model to return only raw code.
  final String prompt =
      'Translate the following $sourceLang code to $targetLang. Only provide the raw code as the output, without any explanation, comments, or markdown formatting like ```.';

  try {
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        // The 'Bearer' token is marked as 'unused' as per the API's documentation for client-side requests.
        'Authorization': 'Bearer unused',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "model": "mistral-small-3.1-24b-instruct-2503", // A capable and fast model for this task.
        "messages": [
          {"role": "system", "content": prompt},
          {"role": "user", "content": code}
        ],
        "temperature": 0.1, // Lower temperature for more deterministic and accurate code translation.
        "max_tokens": 2048,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(utf8.decode(response.bodyBytes)); // Decode using UTF-8 to handle all characters
      if (data != null &&
          data['choices'] is List &&
          data['choices'].isNotEmpty &&
          data['choices'][0]['message'] is Map &&
          data['choices'][0]['message']['content'] is String) {
        
        String translatedCode = data['choices'][0]['message']['content'];
        
        // The model might still occasionally wrap the output in markdown, so we clean it up.
        translatedCode = translatedCode.replaceAll(RegExp(r'^```[\w\s]*\n|```$'), '');
        
        return translatedCode.trim();
      } else {
        // This exception is thrown if the response format is not what we expect.
        throw Exception('Invalid response format from the translation service.');
      }
    } else {
      // Log the detailed error for debugging purposes.
      developer.log(
        'API request failed with status: ${response.statusCode}, body: ${response.body}',
        name: 'translation_logic',
      );
      throw Exception('Failed to translate code. Status code: ${response.statusCode}');
    }
  } on http.ClientException catch (e, s) {
    developer.log(
      'A network client error occurred during translation.',
      name: 'translation_logic',
      error: e,
      stackTrace: s,
    );
    // Re-throwing the original exception is often better for preserving the stack trace.
    rethrow;
  } catch (e, s) {
    developer.log(
      'An unexpected error occurred during translation.',
      name: 'translation_logic',
      error: e,
      stackTrace: s,
    );
    // Throw a more generic exception to the UI layer.
    throw Exception('An unexpected error occurred during translation.');
  }
}
