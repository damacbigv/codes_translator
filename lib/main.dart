
import 'dart:async';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:code_text_field/code_text_field.dart';
import 'package:flutter_highlight/themes/a11y-dark.dart';
import 'package:http/http.dart' as http;
import 'translation_logic.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => CodeTranslatorProvider()),
      ],
      child: const CodeTranslatorApp(),
    ),
  );
}

// --- Providers ---

class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  void toggleTheme() {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }
}

class CodeTranslatorProvider with ChangeNotifier {
  // Editor Controllers
  final CodeController _controllerA =
      CodeController(text: 'print("Hello, World!")\nx = 10');
  final CodeController _controllerB = CodeController();
  CodeController get controllerA => _controllerA;
  CodeController get controllerB => _controllerB;

  // Language Selections
  String _langA = 'python';
  String _langB = 'cpp';
  String get langA => _langA;
  String get langB => _langB;

  String _status = 'Ready.';
  String get status => _status;

  Timer? _debounce;

  CodeTranslatorProvider() {
    _controllerA.addListener(() => _onCodeChanged('A'));
    _controllerB.addListener(() => _onCodeChanged('B'));
    // Initial translation
    _translate('A');
  }

  void _onCodeChanged(String source) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 800), () {
      _translate(source);
    });
  }

  void swapLanguages() {
    final tempLang = _langA;
    _langA = _langB;
    _langB = tempLang;

    final tempCode = _controllerA.text;
    _controllerA.text = _controllerB.text;
    _controllerB.text = tempCode;

    notifyListeners();
  }

  void setLanguage(String editor, String language) {
    if (editor == 'A') {
      _langA = language;
    } else {
      _langB = language;
    }
    notifyListeners();
    _translate('A');
  }

  Future<void> _translate(String sourceKey) async {
    final sourceLang = (sourceKey == 'A') ? _langA : _langB;
    final targetLang = (sourceKey == 'A') ? _langB : _langA;
    final sourceController = (sourceKey == 'A') ? _controllerA : _controllerB;
    final targetController = (sourceKey == 'A') ? _controllerB : _controllerA;

    if (sourceController.text.trim().isEmpty) {
      _status = 'Ready.';
      notifyListeners();
      return;
    }

    _status = 'Translating...';
    notifyListeners();

    try {
      final translatedCode = await performAdvancedTranslation(
          sourceController.text, sourceLang, targetLang);

      targetController.text = translatedCode;
      _status = 'Translation successful.';
    } on http.ClientException {
      if (kIsWeb) {
        _status = 'Error: CORS policy blocks web translation. Please use the Android app.';
      } else {
        _status = 'Error: Network request failed.';
      }
    } catch (_) {
      _status = 'Error: An unexpected error occurred.';
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _controllerA.dispose();
    _controllerB.dispose();
    _debounce?.cancel();
    super.dispose();
  }
}

// --- UI ---

class CodeTranslatorApp extends StatelessWidget {
  const CodeTranslatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'Code Translator',
          theme: _buildTheme(Brightness.light),
          darkTheme: _buildTheme(Brightness.dark),
          themeMode: themeProvider.themeMode,
          home: const TranslatorScreen(),
        );
      },
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    const primaryColor = Colors.deepPurple;
    const secondaryColor = Colors.teal;
    final backgroundColor = brightness == Brightness.light
        ? const Color(0xFFF4F7F9)
        : const Color(0xFF212121);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: brightness,
        secondary: secondaryColor,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(
        ThemeData(brightness: brightness).textTheme,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 4,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 24,
          fontWeight: FontWeight.w600,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}

class TranslatorScreen extends StatelessWidget {
  const TranslatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Code Translator'),
        actions: [
          IconButton(
            icon: const Icon(Icons.brightness_4),
            onPressed: () => Provider.of<ThemeProvider>(context, listen: false)
                .toggleTheme(),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth > 800) {
            return const _WideLayout();
          } else {
            return const _NarrowLayout();
          }
        },
      ),
      bottomNavigationBar: BottomAppBar(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Consumer<CodeTranslatorProvider>(
            builder: (context, provider, child) =>
                Text(provider.status, textAlign: TextAlign.center),
          ),
        ),
      ),
    );
  }
}

class _WideLayout extends StatelessWidget {
  const _WideLayout();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CodeTranslatorProvider>(context);
    return Column(
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(child: EditorPane(editorKey: 'A')),
              Padding(
                padding: const EdgeInsets.only(top: 60.0),
                child: IconButton(
                  icon: const Icon(Icons.swap_horiz, size: 30),
                  onPressed: provider.swapLanguages,
                ),
              ),
              const Expanded(child: EditorPane(editorKey: 'B')),
            ],
          ),
        ),
      ],
    );
  }
}

class _NarrowLayout extends StatelessWidget {
  const _NarrowLayout();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CodeTranslatorProvider>(context);
    final screenHeight = MediaQuery.of(context).size.height;
    return SingleChildScrollView(
      child: Column(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: screenHeight * 0.4),
            child: const EditorPane(editorKey: 'A'),
          ),
          IconButton(
            icon: const Icon(Icons.swap_vert, size: 30),
            onPressed: provider.swapLanguages,
          ),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: screenHeight * 0.4),
            child: const EditorPane(editorKey: 'B'),
          ),
        ],
      ),
    );
  }
}

class EditorPane extends StatelessWidget {
  final String editorKey;
  const EditorPane({super.key, required this.editorKey});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CodeTranslatorProvider>(context);
    final controller =
        editorKey == 'A' ? provider.controllerA : provider.controllerB;
    final language = editorKey == 'A' ? provider.langA : provider.langB;

    return Card(
      elevation: 4,
      margin: const EdgeInsets.all(8),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Theme.of(context).primaryColor.withAlpha(26),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                DropdownButton<String>(
                  value: language,
                  onChanged: (value) => provider.setLanguage(editorKey, value!),
                  items: ['python', 'cpp', 'go', 'basic']
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                ),
                Text(editorKey == 'A' ? 'Source' : 'Target'),
              ],
            ),
          ),
          Expanded(
            child: CodeField(
              controller: controller,
              textStyle: GoogleFonts.firaCode(),
              background: a11yDarkTheme['root']?.backgroundColor,
            ),
          ),
        ],
      ),
    );
  }
}
