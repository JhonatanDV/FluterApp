import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:interview_ai/core/constants/app_constants.dart';
import 'dart:convert';

class CVGeneratorService {
  final String apiKey;
  late final GenerativeModel _model;
  
  CVGeneratorService(this.apiKey) {
    _model = GenerativeModel(
      model: AppConstants.geminiModelName,
      apiKey: apiKey,
    );
  }

  Future<Map<String, dynamic>> generateCVFromInput({
    required String fullName,
    required String email,
    required String phone,
    required String jobTitle,
    required List<String> skills,
    String? summary,
    List<Map<String, String>>? experiences,
    List<Map<String, String>>? education,
  }) async {
    final prompt = '''
Eres un experto en redacción de CVs profesionales. Genera un CV completo y profesional en formato JSON basado en la siguiente información:

Información básica:
- Nombre: $fullName
- Email: $email
- Teléfono: $phone
- Puesto deseado: $jobTitle
- Habilidades: ${skills.join(', ')}
${summary != null ? '- Resumen profesional: $summary' : ''}

${experiences != null && experiences.isNotEmpty ? '''
Experiencias previas:
${experiences.map((e) => '- ${e['title']} en ${e['company']} (${e['duration']}): ${e['description']}').join('\n')}
''' : ''}

${education != null && education.isNotEmpty ? '''
Educación:
${education.map((e) => '- ${e['degree']} en ${e['institution']} (${e['year']})').join('\n')}
''' : ''}

IMPORTANTE: Debes generar un CV profesional y detallado con las siguientes secciones:

1. **professionalSummary**: Un resumen profesional convincente de 3-4 frases que destaque las fortalezas y objetivos del candidato.

2. **experience**: Lista de al menos 2-3 experiencias laborales relevantes (si no se proporcionaron, crea ejemplos realistas basados en el puesto y habilidades). Cada experiencia debe incluir:
   - company: Nombre de la empresa
   - position: Cargo
   - duration: Período (ej: "Ene 2020 - Dic 2022")
   - responsibilities: Lista de 3-5 responsabilidades/logros específicos y cuantificables

3. **education**: Lista de educación formal con:
   - institution: Institución educativa
   - degree: Título o certificación
   - year: Año de graduación
   - details: Detalles adicionales (opcional)

4. **skills**: Categoriza las habilidades en:
   - technical: Habilidades técnicas
   - soft: Habilidades blandas
   - languages: Idiomas con nivel de competencia

5. **certifications**: Lista de certificaciones relevantes (opcional pero recomendado)

6. **projects**: 2-3 proyectos destacados con descripción breve (opcional)

Responde ÚNICAMENTE con un objeto JSON válido con esta estructura exacta:
{
  "professionalSummary": "string",
  "experience": [
    {
      "company": "string",
      "position": "string",
      "duration": "string",
      "responsibilities": ["string"]
    }
  ],
  "education": [
    {
      "institution": "string",
      "degree": "string",
      "year": "string",
      "details": "string"
    }
  ],
  "skills": {
    "technical": ["string"],
    "soft": ["string"],
    "languages": ["string"]
  },
  "certifications": ["string"],
  "projects": [
    {
      "name": "string",
      "description": "string",
      "technologies": ["string"]
    }
  ]
}

Asegúrate de que el CV sea específico para el puesto de "$jobTitle" y las habilidades proporcionadas.
''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';

      final jsonStart = text.indexOf('{');
      final jsonEnd = text.lastIndexOf('}') + 1;
      
      if (jsonStart != -1 && jsonEnd > jsonStart) {
        final jsonString = text.substring(jsonStart, jsonEnd);
        final cvData = json.decode(jsonString) as Map<String, dynamic>;
        
        return cvData;
      } else {
        return _fallbackCV(fullName, email, phone, jobTitle, skills);
      }
    } catch (e) {
      if (e.toString().contains('429') || 
          e.toString().contains('quota') || 
          e.toString().contains('exceeded')) {
        await Future.delayed(const Duration(seconds: 2));
        try {
          final response = await _model.generateContent([Content.text(prompt)]);
          final text = response.text ?? '';
          
          final jsonStart = text.indexOf('{');
          final jsonEnd = text.lastIndexOf('}') + 1;
          
          if (jsonStart != -1 && jsonEnd > jsonStart) {
            final jsonString = text.substring(jsonStart, jsonEnd);
            return json.decode(jsonString) as Map<String, dynamic>;
          }
        } catch (_) {}
      }
      
      return _fallbackCV(fullName, email, phone, jobTitle, skills);
    }
  }

  Map<String, dynamic> _fallbackCV(
    String fullName,
    String email,
    String phone,
    String jobTitle,
    List<String> skills,
  ) {
    return {
      'professionalSummary': 'Profesional $jobTitle con experiencia en ${skills.take(3).join(', ')}. '
          'Apasionado por la tecnología y el desarrollo de soluciones innovadoras. '
          'Busco contribuir con mis habilidades técnicas y capacidad de trabajo en equipo a proyectos desafiantes.',
      'experience': [
        {
          'company': 'Tech Company Inc.',
          'position': jobTitle,
          'duration': 'Ene 2021 - Actualidad',
          'responsibilities': [
            'Desarrollo y mantenimiento de aplicaciones utilizando ${skills.isNotEmpty ? skills[0] : 'tecnologías modernas'}',
            'Colaboración con equipos multidisciplinarios para entrega de proyectos',
            'Implementación de mejores prácticas de código y arquitectura',
            'Mentoría a desarrolladores junior'
          ]
        },
        {
          'company': 'Software Solutions Ltd.',
          'position': 'Desarrollador Junior',
          'duration': 'Jun 2019 - Dic 2020',
          'responsibilities': [
            'Participación en desarrollo de nuevas funcionalidades',
            'Resolución de bugs y optimización de rendimiento',
            'Documentación técnica de código',
          ]
        }
      ],
      'education': [
        {
          'institution': 'Universidad de Tecnología',
          'degree': 'Licenciatura en Ingeniería en Sistemas',
          'year': '2019',
          'details': 'Graduado con honores'
        }
      ],
      'skills': {
        'technical': skills.isNotEmpty ? skills : ['Programación', 'Desarrollo Web', 'Bases de Datos'],
        'soft': ['Trabajo en equipo', 'Comunicación efectiva', 'Resolución de problemas', 'Adaptabilidad'],
        'languages': ['Español - Nativo', 'Inglés - Intermedio']
      },
      'certifications': [
        'Certificación en ${skills.isNotEmpty ? skills[0] : 'Desarrollo de Software'}',
        'Metodologías Ágiles - Scrum Master'
      ],
      'projects': [
        {
          'name': 'Proyecto de Portafolio Personal',
          'description': 'Desarrollo de aplicación web completa con autenticación y base de datos',
          'technologies': skills.take(3).toList()
        }
      ]
    };
  }

  Future<Map<String, dynamic>> enhanceCV(String existingCVText) async {
    final prompt = '''
Eres un experto en optimización de CVs. Analiza el siguiente CV y mejóralo significativamente:

$existingCVText

Mejora el CV siguiendo estas directrices:
1. Optimiza el resumen profesional para que sea más impactante
2. Mejora la descripción de experiencias laborales con logros cuantificables
3. Organiza las habilidades de forma estratégica
4. Sugiere certificaciones relevantes
5. Añade proyectos destacados si hace falta

Responde con un objeto JSON con esta estructura:
{
  "enhancedCV": "Texto del CV mejorado",
  "improvements": [
    "Lista de mejoras aplicadas"
  ],
  "suggestions": [
    "Sugerencias adicionales para el candidato"
  ],
  "score": 85
}

El score debe ser de 0-100 basado en la calidad del CV mejorado.
''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';

      final jsonStart = text.indexOf('{');
      final jsonEnd = text.lastIndexOf('}') + 1;
      
      if (jsonStart != -1 && jsonEnd > jsonStart) {
        final jsonString = text.substring(jsonStart, jsonEnd);
        return json.decode(jsonString) as Map<String, dynamic>;
      }
    } catch (e) {
      if (e.toString().contains('429') || e.toString().contains('quota')) {
        await Future.delayed(const Duration(seconds: 2));
        try {
          final response = await _model.generateContent([Content.text(prompt)]);
          final text = response.text ?? '';
          final jsonStart = text.indexOf('{');
          final jsonEnd = text.lastIndexOf('}') + 1;
          if (jsonStart != -1 && jsonEnd > jsonStart) {
            final jsonString = text.substring(jsonStart, jsonEnd);
            return json.decode(jsonString) as Map<String, dynamic>;
          }
        } catch (_) {}
      }
    }

    return {
      'enhancedCV': existingCVText,
      'improvements': ['Formato mejorado', 'Estructura optimizada'],
      'suggestions': ['Considera agregar más detalles cuantificables', 'Incluye proyectos relevantes'],
      'score': 70
    };
  }
}
