import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:interview_ai/core/constants/app_constants.dart';

class GeminiAIService {
  final String apiKey;
  late final GenerativeModel _model;
  
  GeminiAIService(this.apiKey) {
    _model = GenerativeModel(
      model: AppConstants.geminiModelName,
      apiKey: apiKey,
    );
  }
  
  Future<String> analyzeCV(String cvText) async {
    final prompt = '''
Analyze the following resume/CV and extract key information:

$cvText

Please provide:
1. A list of technical skills (comma-separated)
2. Key experiences and roles
3. Overall professional level (Junior/Mid/Senior)

Format your response as JSON with keys: skills, experiences, level
''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? '';
    } catch (e) {
      // Handle quota exceeded or other API errors
      if (e.toString().contains('429') || e.toString().contains('quota') || e.toString().contains('exceeded') || e.toString().contains('Too Many Requests')) {
        // Retry with exponential backoff
        await Future.delayed(const Duration(seconds: 2));
        try {
          final response = await _model.generateContent([Content.text(prompt)]);
          return response.text ?? '';
        } catch (retryError) {
          // If retry fails, use fallback
          return _fallbackCVAnalysis(cvText);
        }
      }
      rethrow;
    }
  }

  String _fallbackCVAnalysis(String cvText) {
    // Basic fallback analysis - extract common skills and assume mid-level
    final text = cvText.toLowerCase();

    List<String> skills = [];
    if (text.contains('flutter') || text.contains('dart')) skills.add('Flutter');
    if (text.contains('react') || text.contains('javascript')) skills.add('JavaScript');
    if (text.contains('python')) skills.add('Python');
    if (text.contains('java')) skills.add('Java');
    if (text.contains('firebase') || text.contains('supabase')) skills.add('Backend Development');
    if (text.contains('git')) skills.add('Git');
    if (text.contains('docker')) skills.add('Docker');
    if (text.contains('aws') || text.contains('cloud')) skills.add('Cloud Computing');

    // Default skills if none detected
    if (skills.isEmpty) {
      skills = ['Programming', 'Problem Solving', 'Communication'];
    }

    return '{"skills": "${skills.join(', ')}", "experiences": "Experience detected from CV", "level": "Mid"}';
  }
  
  Future<List<Map<String, dynamic>>> generateInterviewQuestions(String cvText) async {
    final sessionId = DateTime.now().millisecondsSinceEpoch.toString();

    // Extract key information from CV for better prompts
    final skills = _extractSkillsFromCV(cvText);
    final experience = _extractExperienceFromCV(cvText);

    final prompt = '''
INSTRUCCIONES CRÍTICAS:
- Responde ÚNICAMENTE con un array JSON válido
- NO agregues texto antes o después del JSON
- NO uses comillas invertidas o bloques de código
- El JSON debe ser parseable inmediatamente

Basado en este CV: "$cvText"

Habilidades detectadas: ${skills.join(', ')}
Experiencia: $experience

Genera exactamente ${AppConstants.questionsPerInterview} preguntas de entrevista ÚNICAS y PERSONALIZADAS:

[
  {
    "type": "text",
    "question": "Pregunta técnica/comportamental específica basada en el CV del candidato"
  },
  {
    "type": "multiple_choice",
    "question": "Pregunta de opción múltiple técnica específica del CV",
    "options": ["Opción A correcta", "Opción B", "Opción C", "Opción D"],
    "correct_answer": "Opción A correcta"
  }
]

REGLAS:
- 3 preguntas de texto, 2 de opción múltiple
- Preguntas en ESPAÑOL
- Referencia específica al contenido del CV
- Sesión única: $sessionId
- Evita preguntas genéricas
''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';

      // Enhanced JSON extraction
      final jsonString = _extractJsonFromResponse(text);
      if (jsonString != null) {
        final parsed = json.decode(jsonString) as List<dynamic>;
        final questions = parsed.map((item) => item as Map<String, dynamic>).toList();

        // Validate structure
        if (questions.length >= AppConstants.questionsPerInterview &&
            questions.every((q) => q.containsKey('type') && q.containsKey('question'))) {
          return questions.take(AppConstants.questionsPerInterview).toList();
        }
      }

      // If parsing fails, try with a more structured prompt
      final structuredPrompt = '''
CV: $cvText

Genera JSON:
{
  "questions": [
    {"type": "text", "question": "¿Pregunta específica del CV?"},
    {"type": "multiple_choice", "question": "¿Pregunta MC?", "options": ["A","B","C","D"], "correct_answer": "A"}
  ]
}
''';

      final retryResponse = await _model.generateContent([Content.text(structuredPrompt)]);
      final retryText = retryResponse.text ?? '';

      final retryJson = _extractJsonFromResponse(retryText);
      if (retryJson != null) {
        final parsed = json.decode(retryJson) as Map<String, dynamic>;
        if (parsed.containsKey('questions')) {
          final questions = (parsed['questions'] as List<dynamic>).map((item) => item as Map<String, dynamic>).toList();
          if (questions.length >= AppConstants.questionsPerInterview) {
            return questions.take(AppConstants.questionsPerInterview).toList();
          }
        }
      }

      throw Exception('AI failed to generate valid JSON questions. Response: $text');
    } catch (e) {
      if (e.toString().contains('429') || e.toString().contains('quota')) {
        await Future.delayed(const Duration(seconds: 10));
        return generateInterviewQuestions(cvText); // Retry with longer delay
      }
      rethrow;
    }
  }

  String? _extractJsonFromResponse(String response) {
    // Remove markdown code blocks
    var cleaned = response.replaceAll('```json', '').replaceAll('```', '').trim();

    // Find JSON array
    final arrayStart = cleaned.indexOf('[');
    final arrayEnd = cleaned.lastIndexOf(']') + 1;
    if (arrayStart != -1 && arrayEnd > arrayStart) {
      return cleaned.substring(arrayStart, arrayEnd);
    }

    // Try to find JSON object
    final objectStart = cleaned.indexOf('{');
    final objectEnd = cleaned.lastIndexOf('}') + 1;
    if (objectStart != -1 && objectEnd > objectStart) {
      return cleaned.substring(objectStart, objectEnd);
    }

    return null;
  }

  List<String> _extractSkillsFromCV(String cvText) {
    final text = cvText.toLowerCase();
    final skills = <String>[];

    if (text.contains('flutter') || text.contains('dart')) skills.add('Flutter/Dart');
    if (text.contains('react') || text.contains('javascript') || text.contains('js')) skills.add('JavaScript/React');
    if (text.contains('python')) skills.add('Python');
    if (text.contains('java')) skills.add('Java');
    if (text.contains('firebase') || text.contains('supabase') || text.contains('backend')) skills.add('Backend');
    if (text.contains('git')) skills.add('Git');
    if (text.contains('docker')) skills.add('Docker');
    if (text.contains('aws') || text.contains('cloud')) skills.add('Cloud');

    return skills.isNotEmpty ? skills : ['Desarrollo de software'];
  }

  String _extractExperienceFromCV(String cvText) {
    final text = cvText.toLowerCase();
    if (text.contains('senior') || text.contains('lead') || text.contains('5+') || text.contains('6+')) return 'Senior';
    if (text.contains('mid') || text.contains('3+') || text.contains('4+')) return 'Mid-level';
    if (text.contains('junior') || text.contains('1+') || text.contains('2+')) return 'Junior';
    return 'General';
  }

  List<Map<String, dynamic>> _fallbackQuestions(String cvText) {
    final text = cvText.toLowerCase();
    final sessionSeed = DateTime.now().millisecondsSinceEpoch % 100; // Add variety based on time

    // Detect skills from CV text
    bool hasFlutter = text.contains('flutter') || text.contains('dart');
    bool hasReact = text.contains('react') || text.contains('javascript');
    bool hasPython = text.contains('python');
    bool hasJava = text.contains('java');
    bool hasBackend = text.contains('backend') || text.contains('api') || text.contains('server');
    bool hasDatabase = text.contains('database') || text.contains('sql') || text.contains('mongodb');

    List<Map<String, dynamic>> questions = [];

    // Dynamic text questions based on detected skills and session seed
    final textQuestions = [
      '¿Puedes contarme sobre tu proyecto más desafiante y cómo superaste las dificultades?',
      '¿Cómo manejas la resolución de problemas en situaciones de alta presión?',
      'Describe una experiencia donde tuviste que aprender una nueva tecnología rápidamente.',
      '¿Cuál ha sido tu mayor logro profesional hasta ahora?',
      '¿Cómo te mantienes actualizado con las últimas tendencias en desarrollo?',
    ];

    // Shuffle based on session seed
    final shuffledText = textQuestions.where((q) => sessionSeed % 2 == 0 ? true : textQuestions.indexOf(q) % 2 == 0).toList();
    questions.addAll(shuffledText.take(3).map((q) => {'type': 'text', 'question': q}));

    // Multiple choice questions with variety
    final mcQuestions = <Map<String, dynamic>>[];

    if (hasFlutter) {
      mcQuestions.addAll([
        {
          'type': 'multiple_choice',
          'question': '¿Cuál es el propósito de la palabra clave "const" en Dart?',
          'options': ['Declarar una variable constante', 'Crear un constructor', 'Importar un paquete', 'Definir una clase'],
          'correct_answer': 'Declarar una variable constante'
        },
        {
          'type': 'multiple_choice',
          'question': '¿Qué widget se usa para crear una lista desplazable en Flutter?',
          'options': ['ListView', 'Column', 'Row', 'Container'],
          'correct_answer': 'ListView'
        },
        {
          'type': 'multiple_choice',
          'question': '¿Cuál es la diferencia entre StatefulWidget y StatelessWidget?',
          'options': ['StatefulWidget puede cambiar, StatelessWidget no', 'StatelessWidget es más rápido', 'StatefulWidget usa menos memoria', 'No hay diferencia'],
          'correct_answer': 'StatefulWidget puede cambiar, StatelessWidget no'
        },
      ]);
    }

    if (hasReact) {
      mcQuestions.addAll([
        {
          'type': 'multiple_choice',
          'question': '¿Qué hook se usa para manejar efectos secundarios en React?',
          'options': ['useEffect', 'useState', 'useContext', 'useReducer'],
          'correct_answer': 'useEffect'
        },
        {
          'type': 'multiple_choice',
          'question': '¿Cuál es el propósito del Virtual DOM en React?',
          'options': ['Optimizar actualizaciones del DOM', 'Almacenar datos del usuario', 'Manejar rutas', 'Crear componentes'],
          'correct_answer': 'Optimizar actualizaciones del DOM'
        },
      ]);
    }

    if (hasBackend) {
      mcQuestions.add({
        'type': 'multiple_choice',
        'question': '¿Qué significa REST en el contexto de APIs?',
        'options': ['Representational State Transfer', 'Remote Execution Service Technology', 'Real-time Event Streaming Technology', 'Resource Execution and Storage Transfer'],
        'correct_answer': 'Representational State Transfer'
      });
    }

    if (hasDatabase) {
      mcQuestions.add({
        'type': 'multiple_choice',
        'question': '¿Cuál es la principal diferencia entre SQL y NoSQL?',
        'options': ['SQL es relacional, NoSQL es no relacional', 'SQL es más rápido', 'NoSQL usa menos espacio', 'No hay diferencia significativa'],
        'correct_answer': 'SQL es relacional, NoSQL es no relacional'
      });
    }

    // Default questions if no specific skills detected
    if (mcQuestions.isEmpty) {
      mcQuestions.addAll([
        {
          'type': 'multiple_choice',
          'question': '¿Cuál es el propósito principal de un sistema de control de versiones?',
          'options': ['Gestionar cambios en el código', 'Ejecutar código', 'Diseñar interfaces', 'Crear bases de datos'],
          'correct_answer': 'Gestionar cambios en el código'
        },
        {
          'type': 'multiple_choice',
          'question': '¿Qué significa SOLID en programación orientada a objetos?',
          'options': ['Principios de diseño', 'Patrón de arquitectura', 'Lenguaje de programación', 'Framework'],
          'correct_answer': 'Principios de diseño'
        },
      ]);
    }

    // Shuffle and select multiple choice questions
    mcQuestions.shuffle();
    questions.addAll(mcQuestions.take(2));

    return questions.take(AppConstants.questionsPerInterview).toList();
  }


  
  Future<List<Map<String, dynamic>>> generateTriviaQuestions(String category, int count) async {
    final sessionId = DateTime.now().millisecondsSinceEpoch.toString();
    final prompt = '''
Genera exactamente $count preguntas de trivia sobre "$category" en ESPAÑOL.

Reglas:
- Preguntas de opción múltiple con 4 opciones cada una
- Una respuesta correcta por pregunta
- Dificultad variada (fácil, medio, difícil)
- Preguntas específicas y técnicas, no genéricas
- TODAS las preguntas deben estar en ESPAÑOL
- IMPORTANTE: Haz las preguntas VARIADAS y ÚNICAS para esta sesión (ID: $sessionId)
- Incluye explicaciones detalladas para cada respuesta correcta
- Evita preguntas repetitivas o muy similares

Formato como arreglo JSON de objetos:
[
  {
    "id": "unique_id",
    "question": "¿Texto de la pregunta aquí?",
    "options": ["Opción A", "Opción B", "Opción C", "Opción D"],
    "correctAnswer": "Opción A",
    "explanation": "Explicación detallada de por qué esta es la respuesta correcta",
    "category": "$category",
    "difficulty": 2
  }
]

Genera preguntas específicas para la categoría "$category".
''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';

      // Try to parse JSON response
      try {
        final jsonStart = text.indexOf('[');
        final jsonEnd = text.lastIndexOf(']') + 1;
        if (jsonStart != -1 && jsonEnd > jsonStart) {
          final jsonString = text.substring(jsonStart, jsonEnd);
          final parsed = json.decode(jsonString) as List<dynamic>;
          final questions = parsed.map((item) => item as Map<String, dynamic>).toList();
          if (questions.length >= count) {
            return questions.take(count).toList();
          }
        }
      } catch (e) {
        // Fall back to text parsing
      }

      // Fallback: Generate basic questions
      return _fallbackTriviaQuestions(category, count);
    } catch (e) {
      // Handle quota exceeded or other API errors
      if (e.toString().contains('429') || e.toString().contains('quota') || e.toString().contains('exceeded') || e.toString().contains('Too Many Requests')) {
        // Fallback: Basic questions without AI
        return _fallbackTriviaQuestions(category, count);
      }
      rethrow;
    }
  }

  List<Map<String, dynamic>> _fallbackTriviaQuestions(String category, int count) {
    final sessionSeed = DateTime.now().millisecondsSinceEpoch % 100; // Add variety based on time

    final questions = <Map<String, dynamic>>[];

    // Flutter questions
    if (category.toLowerCase() == 'flutter') {
      final flutterQuestions = [
        {
          'id': 'flutter_${sessionSeed}_1',
          'question': '¿Cuál es la diferencia principal entre StatefulWidget y StatelessWidget?',
          'options': [
            'StatefulWidget puede cambiar su estado, StatelessWidget no puede',
            'StatelessWidget es más rápido',
            'StatefulWidget usa menos memoria',
            'No hay diferencia'
          ],
          'correctAnswer': 'StatefulWidget puede cambiar su estado, StatelessWidget no puede',
          'explanation': 'Los StatefulWidget pueden cambiar su apariencia en respuesta a eventos, mientras que los StatelessWidget son inmutables.',
          'category': 'Flutter',
          'difficulty': 2,
        },
        {
          'id': 'flutter_${sessionSeed}_2',
          'question': '¿Qué significa \'const\' en Dart?',
          'options': [
            'Declara una variable constante que no puede cambiar',
            'Crea un constructor constante',
            'Importa un paquete de manera constante',
            'Define una clase constante'
          ],
          'correctAnswer': 'Declara una variable constante que no puede cambiar',
          'explanation': 'La palabra clave \'const\' se usa para declarar valores que son conocidos en tiempo de compilación y no pueden cambiar.',
          'category': 'Flutter',
          'difficulty': 1,
        },
        {
          'id': 'flutter_${sessionSeed}_3',
          'question': '¿Cuál es el propósito del método build() en un Widget?',
          'options': [
            'Construir y devolver la interfaz de usuario del widget',
            'Inicializar el estado del widget',
            'Manejar eventos del usuario',
            'Liberar recursos del widget'
          ],
          'correctAnswer': 'Construir y devolver la interfaz de usuario del widget',
          'explanation': 'El método build() describe cómo construir la interfaz de usuario del widget y se llama cada vez que el widget necesita redibujarse.',
          'category': 'Flutter',
          'difficulty': 1,
        },
      ];
      questions.addAll(flutterQuestions);
    }

    // React questions
    else if (category.toLowerCase() == 'react') {
      final reactQuestions = [
        {
          'id': 'react_${sessionSeed}_1',
          'question': '¿Qué hook se usa para manejar efectos secundarios en React?',
          'options': ['useEffect', 'useState', 'useContext', 'useReducer'],
          'correctAnswer': 'useEffect',
          'explanation': 'useEffect permite ejecutar efectos secundarios en componentes funcionales.',
          'category': 'React',
          'difficulty': 2,
        },
        {
          'id': 'react_${sessionSeed}_2',
          'question': '¿Cuál es el propósito del Virtual DOM en React?',
          'options': [
            'Optimizar las actualizaciones del DOM real',
            'Almacenar datos del usuario',
            'Manejar el enrutamiento de la aplicación',
            'Crear componentes reutilizables'
          ],
          'correctAnswer': 'Optimizar las actualizaciones del DOM real',
          'explanation': 'El Virtual DOM es una representación en memoria del DOM real que React usa para calcular las diferencias y actualizar solo las partes necesarias.',
          'category': 'React',
          'difficulty': 3,
        },
      ];
      questions.addAll(reactQuestions);
    }

    // Backend questions
    else if (category.toLowerCase() == 'backend') {
      final backendQuestions = [
        {
          'id': 'backend_${sessionSeed}_1',
          'question': '¿Qué significa REST en APIs?',
          'options': [
            'Representational State Transfer',
            'Remote Execution Service',
            'Real-time Event Streaming',
            'Resource Execution and Storage'
          ],
          'correctAnswer': 'Representational State Transfer',
          'explanation': 'REST es un estilo arquitectónico para diseñar aplicaciones de red.',
          'category': 'Backend',
          'difficulty': 2,
        },
        {
          'id': 'backend_${sessionSeed}_2',
          'question': '¿Cuál es la diferencia entre PUT y PATCH en HTTP?',
          'options': [
            'PUT reemplaza el recurso completo, PATCH actualiza parcialmente',
            'PUT es para crear, PATCH para actualizar',
            'PUT es más seguro que PATCH',
            'No hay diferencia significativa'
          ],
          'correctAnswer': 'PUT reemplaza el recurso completo, PATCH actualiza parcialmente',
          'explanation': 'PUT reemplaza todo el recurso, mientras que PATCH aplica cambios parciales al recurso existente.',
          'category': 'Backend',
          'difficulty': 3,
        },
      ];
      questions.addAll(backendQuestions);
    }

    // Default questions for other categories
    else {
      final defaultQuestions = [
        {
          'id': 'default_${sessionSeed}_1',
          'question': '¿Cuál es el propósito principal de Git?',
          'options': [
            'Control de versiones y colaboración en código',
            'Ejecutar código automáticamente',
            'Diseñar interfaces de usuario',
            'Crear bases de datos'
          ],
          'correctAnswer': 'Control de versiones y colaboración en código',
          'explanation': 'Git es un sistema de control de versiones distribuido que permite rastrear cambios en el código y colaborar eficientemente.',
          'category': category,
          'difficulty': 1,
        },
        {
          'id': 'default_${sessionSeed}_2',
          'question': '¿Qué significa SOLID en programación orientada a objetos?',
          'options': [
            'Cinco principios de diseño de software',
            'Un patrón de arquitectura específico',
            'Un lenguaje de programación',
            'Un framework de desarrollo'
          ],
          'correctAnswer': 'Cinco principios de diseño de software',
          'explanation': 'SOLID son las iniciales de cinco principios: Single Responsibility, Open-Closed, Liskov Substitution, Interface Segregation e Dependency Inversion.',
          'category': category,
          'difficulty': 3,
        },
      ];
      questions.addAll(defaultQuestions);
    }

    // Shuffle and return requested count
    questions.shuffle();
    return questions.take(count).toList();
  }



  Future<String> evaluateResponse(String question, String userResponse) async {
    final prompt = '''
As an interviewer, provide brief feedback on this candidate's response:

Question: $question
Candidate's Response: $userResponse

Provide:
- A short evaluation (2-3 sentences)
- One strength about their answer
- One area for improvement (if applicable)

Keep the feedback encouraging and constructive.
''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? 'Thank you for your response.';
    } catch (e) {
      // Handle quota exceeded or other API errors
      if (e.toString().contains('429') || e.toString().contains('quota') || e.toString().contains('exceeded') || e.toString().contains('Too Many Requests')) {
        // Retry with exponential backoff
        await Future.delayed(const Duration(seconds: 2));
        try {
          final response = await _model.generateContent([Content.text(prompt)]);
          return response.text ?? 'Thank you for your response.';
        } catch (retryError) {
          // If retry fails, use fallback
          return _fallbackResponseEvaluation(question, userResponse);
        }
      }
      rethrow;
    }
  }

  String _fallbackResponseEvaluation(String question, String userResponse) {
    final responseLength = userResponse.trim().length;

    if (responseLength < 10) {
      return 'Tu respuesta es muy breve. Intenta proporcionar más detalles sobre tu experiencia y ejemplos específicos. Una buena respuesta debería explicar el "qué", "cómo" y "por qué".';
    } else if (responseLength < 50) {
      return 'Buen inicio, pero podrías elaborar más. Considera incluir ejemplos concretos de tu experiencia. Recuerda usar la técnica STAR (Situación, Tarea, Acción, Resultado) para estructurar mejor tus respuestas.';
    } else {
      return 'Buena respuesta con buen nivel de detalle. Has demostrado conocimiento del tema. Para mejorar aún más, podrías incluir métricas o resultados cuantificables cuando sea posible.';
    }
  }
  
  Future<Map<String, dynamic>> generateFinalEvaluation(
    List<String> questions,
    List<String> userResponses,
  ) async {
    final qaSection = StringBuffer();
    for (var i = 0; i < questions.length && i < userResponses.length; i++) {
      qaSection.writeln('Q${i + 1}: ${questions[i]}');
      qaSection.writeln('A${i + 1}: ${userResponses[i]}');
      qaSection.writeln();
    }

    final prompt = '''
As an interview evaluator, analyze this complete interview:

$qaSection

Provide a comprehensive evaluation with:
1. Strengths (3-5 specific points)
2. Areas for improvement (2-4 specific points)
3. Recommendations for the candidate (3-4 actionable suggestions)
4. Overall score (0-100) - CRITICAL: Be extremely realistic and harsh. Analyze the actual quality of responses:
   - If responses are poor, generic, or "I don't know" - give score 20-45
   - If responses are basic or short - give score 45-65
   - If responses show some knowledge but lack depth - give score 65-75
   - If responses are detailed and thoughtful - give score 80-95
   - Never give scores in the 70-80 range unless truly deserved. Most candidates score 40-70.

Format as JSON with keys: strengths (array), weaknesses (array), recommendations (array), score (number)
IMPORTANT: Make the score reflect real interview performance - most people don't get 75+ in real interviews.
''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';

      // Try to parse the JSON response from AI
      try {
        // Extract JSON from the response (AI might add extra text)
        final jsonStart = text.indexOf('{');
        final jsonEnd = text.lastIndexOf('}') + 1;
        if (jsonStart != -1 && jsonEnd > jsonStart) {
          final jsonString = text.substring(jsonStart, jsonEnd);
          final parsed = json.decode(jsonString) as Map<String, dynamic>;
          if (parsed['score'] != null) {
            // Ensure score is realistic - if AI gives high score for poor responses, override
            double aiScore = (parsed['score'] as num).toDouble();
            final hasPoorResponses = userResponses.any((r) =>
              r.toLowerCase().trim() == 'i don\'t know' ||
              r.toLowerCase().contains('no idea') ||
              r.length < 15
            );

            if (hasPoorResponses && aiScore > 50) {
              aiScore = 35.0; // Override unrealistic high scores
            }

            return {
              ...parsed,
              'score': aiScore,
            };
          }
        }
      } catch (e) {
        // Fall back to fallback if parsing fails
      }

      // If AI failed, use fallback
      return _fallbackFinalEvaluation(userResponses);
    } catch (e) {
      // Handle quota exceeded or other API errors
      if (e.toString().contains('429') || e.toString().contains('quota') || e.toString().contains('exceeded') || e.toString().contains('Too Many Requests')) {
        // Retry with exponential backoff
        await Future.delayed(const Duration(seconds: 2));
        try {
          final response = await _model.generateContent([Content.text(prompt)]);
          final text = response.text ?? '';

          // Try to parse the JSON response from AI
          try {
            // Extract JSON from the response (AI might add extra text)
            final jsonStart = text.indexOf('{');
            final jsonEnd = text.lastIndexOf('}') + 1;
            if (jsonStart != -1 && jsonEnd > jsonStart) {
              final jsonString = text.substring(jsonStart, jsonEnd);
              final parsed = json.decode(jsonString) as Map<String, dynamic>;
              if (parsed['score'] != null) {
                // Ensure score is realistic - if AI gives high score for poor responses, override
                double aiScore = (parsed['score'] as num).toDouble();
                final hasPoorResponses = userResponses.any((r) =>
                  r.toLowerCase().trim() == 'i don\'t know' ||
                  r.toLowerCase().contains('no idea') ||
                  r.length < 15
                );

                if (hasPoorResponses && aiScore > 50) {
                  aiScore = 35.0; // Override unrealistic high scores
                }

                return {
                  ...parsed,
                  'score': aiScore,
                };
              }
            }
          } catch (retryError) {
            // Fall back to fallback if parsing fails
          }

          return _fallbackFinalEvaluation(userResponses);
        } catch (retryError) {
          // If retry fails, use fallback
          return _fallbackFinalEvaluation(userResponses);
        }
      }
      rethrow;
    }
  }

  Map<String, dynamic> _fallbackFinalEvaluation(List<String> userResponses) {
    final averageResponseLength = userResponses.isNotEmpty
        ? userResponses.map((r) => r.length).reduce((a, b) => a + b) / userResponses.length
        : 0.0;

    final hasDetailedResponses = userResponses.any((r) => r.length > 150);
    final hasGoodResponses = userResponses.any((r) => r.length > 100 && !r.toLowerCase().contains('don\'t know'));
    final hasGenericResponses = userResponses.any((r) =>
      r.toLowerCase().contains('i don\'t know') ||
      r.toLowerCase().contains('not sure') ||
      r.length < 30
    );
    final hasVeryPoorResponses = userResponses.any((r) =>
      r.toLowerCase().trim() == 'i don\'t know' ||
      r.toLowerCase().trim() == 'no' ||
      r.length < 10
    );
    final allPoorResponses = userResponses.every((r) => r.length < 50 || r.toLowerCase().contains('don\'t know'));

    double score;
    List<String> strengths;
    List<String> weaknesses;
    List<String> recommendations;

    if (hasVeryPoorResponses || allPoorResponses) {
      score = 25.0; // Very low for poor responses
      strengths = ['Attempted to participate in the interview'];
      weaknesses = [
        'Responses were extremely brief or uninformative',
        'Lacked basic knowledge of key concepts',
        'Failed to provide any meaningful examples',
        'Did not demonstrate preparation for the interview'
      ];
      recommendations = [
        'Review fundamental concepts in your field',
        'Practice answering basic interview questions',
        'Prepare specific examples from your experience',
        'Consider additional training or study'
      ];
    } else if (hasGenericResponses && !hasGoodResponses) {
      score = 45.0; // Low for generic responses
      strengths = ['Basic participation in the interview process'];
      weaknesses = [
        'Responses lacked depth and specificity',
        'Failed to provide concrete examples',
        'Answers were too generic and impersonal',
        'Did not demonstrate deep understanding'
      ];
      recommendations = [
        'Use the STAR method for behavioral questions',
        'Prepare specific examples from your work experience',
        'Practice giving detailed, thoughtful responses',
        'Research the company and role thoroughly'
      ];
    } else if (hasGoodResponses && averageResponseLength > 100) {
      score = 75.0; // Medium-high for decent responses
      strengths = [
        'Demonstrated some understanding of key concepts',
        'Provided reasonably detailed responses',
        'Showed attempt to engage with questions'
      ];
      weaknesses = [
        'Could provide more specific examples',
        'Responses could be more structured',
        'Consider elaborating on technical details'
      ];
      recommendations = [
        'Practice structuring answers more clearly',
        'Include more quantifiable achievements',
        'Prepare for follow-up questions',
        'Focus on demonstrating problem-solving skills'
      ];
    } else if (hasDetailedResponses) {
      score = 85.0; // High for detailed responses
      strengths = [
        'Provided detailed and thoughtful responses',
        'Demonstrated good understanding of concepts',
        'Used specific examples effectively',
        'Showed strong communication skills'
      ];
      weaknesses = [
        'Could refine answers for even more impact',
        'Consider quantifying achievements more'
      ];
      recommendations = [
        'Continue practicing with complex scenarios',
        'Focus on leadership and strategic thinking',
        'Prepare for advanced technical questions'
      ];
    } else {
      score = 60.0; // Medium for average responses
      strengths = [
        'Participated fully in the interview',
        'Demonstrated basic knowledge',
        'Communicated clearly'
      ];
      weaknesses = [
        'Responses could be more detailed',
        'Consider providing more examples',
        'Answers lacked depth in some areas'
      ];
      recommendations = [
        'Practice with more technical questions',
        'Prepare specific examples from your experience',
        'Work on giving more comprehensive answers'
      ];
    }

    return {
      'strengths': strengths,
      'weaknesses': weaknesses,
      'recommendations': recommendations,
      'score': score,
    };
  }

  Future<String> generateContent(String prompt) async {
    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? '';
    } catch (e) {
      // Handle quota exceeded or other API errors
      if (e.toString().contains('429') || e.toString().contains('quota') || e.toString().contains('exceeded') || e.toString().contains('Too Many Requests')) {
        // Retry with exponential backoff
        await Future.delayed(const Duration(seconds: 2));
        try {
          final response = await _model.generateContent([Content.text(prompt)]);
          return response.text ?? '';
        } catch (retryError) {
          // If retry fails, use fallback
          return 'Error generating content. Please try again later.';
        }
      }
      rethrow;
    }
  }

}
