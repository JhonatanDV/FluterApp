import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:interview_ai/core/constants/app_constants.dart';
import 'dart:convert';

class PortfolioGeneratorService {
  final String apiKey;
  late final GenerativeModel _model;
  
  PortfolioGeneratorService(this.apiKey) {
    _model = GenerativeModel(
      model: AppConstants.geminiModelName,
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.9,
        topK: 40,
        topP: 0.95,
        maxOutputTokens: 2048,
      ),
    );
  }

  Future<Map<String, dynamic>> generatePortfolio({
    required String fullName,
    required String jobTitle,
    required List<String> skills,
    required List<Map<String, String>> projects,
    List<String>? imageUrls,
    String? bio,
  }) async {
    final prompt = '''
Eres un diseñador experto de portafolios profesionales. Genera un portafolio visual atractivo en formato JSON basado en:

Información Personal:
- Nombre: $fullName
- Puesto: $jobTitle
- Biografía: ${bio ?? 'Profesional apasionado en $jobTitle'}
- Habilidades: ${skills.join(', ')}

Proyectos:
${projects.map((p) => '- ${p['name']}: ${p['description']} (Tecnologías: ${p['technologies']})').join('\n')}

${imageUrls != null && imageUrls.isNotEmpty ? 'Imágenes disponibles: ${imageUrls.length}' : ''}

Genera un portafolio profesional con:

1. **layout**: Estructura del diseño
   - type: 'grid', 'masonry', 'timeline', o 'cards'
   - columns: número de columnas (1-4)
   - spacing: espaciado entre elementos

2. **colorScheme**: Paleta de colores
   - primary: Color principal hexadecimal
   - secondary: Color secundario hexadecimal
   - accent: Color de acento hexadecimal
   - background: Color de fondo hexadecimal
   - text: Color de texto hexadecimal

3. **sections**: Lista de secciones del portafolio
   - Cada sección debe incluir: title, content, type ('text', 'images', 'timeline', 'skills')
   - Para proyectos, incluye visuales atractivos
   - Para habilidades, usa representación visual (barras, gráficos)

4. **projectCards**: Diseño de tarjetas de proyecto
   - Cada tarjeta: title, description, technologies, imageIndex (si hay imágenes), highlights
   - highlights: lista de 2-3 logros clave del proyecto

5. **typography**: Configuración de tipografía
   - headingFont: nombre de fuente para encabezados
   - bodyFont: nombre de fuente para texto
   - sizes: tamaños (h1, h2, h3, body)

6. **exportFormats**: Formatos de exportación disponibles
   - Lista: ['PDF', 'HTML', 'Image']

Responde ÚNICAMENTE con un objeto JSON válido:
{
  "layout": {
    "type": "string",
    "columns": number,
    "spacing": number
  },
  "colorScheme": {
    "primary": "string",
    "secondary": "string",
    "accent": "string",
    "background": "string",
    "text": "string"
  },
  "sections": [
    {
      "title": "string",
      "content": "string",
      "type": "string"
    }
  ],
  "projectCards": [
    {
      "title": "string",
      "description": "string",
      "technologies": ["string"],
      "imageIndex": number,
      "highlights": ["string"]
    }
  ],
  "typography": {
    "headingFont": "string",
    "bodyFont": "string",
    "sizes": {
      "h1": number,
      "h2": number,
      "h3": number,
      "body": number
    }
  },
  "exportFormats": ["string"]
}

Crea un portafolio visualmente atractivo y profesional para un $jobTitle.
''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';

      final jsonStart = text.indexOf('{');
      final jsonEnd = text.lastIndexOf('}') + 1;
      
      if (jsonStart != -1 && jsonEnd > jsonStart) {
        final jsonString = text.substring(jsonStart, jsonEnd);
        final portfolioData = json.decode(jsonString) as Map<String, dynamic>;
        
        return {
          ...portfolioData,
          'metadata': {
            'createdAt': DateTime.now().toIso8601String(),
            'fullName': fullName,
            'jobTitle': jobTitle,
          }
        };
      } else {
        return _fallbackPortfolio(fullName, jobTitle, skills, projects);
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
            final portfolioData = json.decode(jsonString) as Map<String, dynamic>;
            return {
              ...portfolioData,
              'metadata': {
                'createdAt': DateTime.now().toIso8601String(),
                'fullName': fullName,
                'jobTitle': jobTitle,
              }
            };
          }
        } catch (_) {}
      }
      
      return _fallbackPortfolio(fullName, jobTitle, skills, projects);
    }
  }

  Map<String, dynamic> _fallbackPortfolio(
    String fullName,
    String jobTitle,
    List<String> skills,
    List<Map<String, String>> projects,
  ) {
    return {
      'layout': {
        'type': 'grid',
        'columns': 2,
        'spacing': 16
      },
      'colorScheme': {
        'primary': '#2563eb',
        'secondary': '#64748b',
        'accent': '#f59e0b',
        'background': '#ffffff',
        'text': '#1e293b'
      },
      'sections': [
        {
          'title': 'Acerca de mí',
          'content': 'Soy $fullName, un profesional $jobTitle apasionado por crear soluciones innovadoras.',
          'type': 'text'
        },
        {
          'title': 'Habilidades',
          'content': skills.join(', '),
          'type': 'skills'
        },
        {
          'title': 'Proyectos',
          'content': 'Mis proyectos destacados',
          'type': 'images'
        }
      ],
      'projectCards': projects.map((project) => {
        'title': project['name'] ?? 'Proyecto',
        'description': project['description'] ?? 'Descripción del proyecto',
        'technologies': (project['technologies'] ?? '').split(',').map((t) => t.trim()).toList(),
        'imageIndex': 0,
        'highlights': [
          'Desarrollo completo del proyecto',
          'Implementación de mejores prácticas',
          'Entrega exitosa a cliente'
        ]
      }).toList(),
      'typography': {
        'headingFont': 'Montserrat',
        'bodyFont': 'Roboto',
        'sizes': {
          'h1': 48,
          'h2': 36,
          'h3': 24,
          'body': 16
        }
      },
      'exportFormats': ['PDF', 'HTML', 'Image'],
      'metadata': {
        'createdAt': DateTime.now().toIso8601String(),
        'fullName': fullName,
        'jobTitle': jobTitle,
      }
    };
  }

  Future<String> generatePortfolioDescription(
    Map<String, dynamic> portfolioData,
  ) async {
    final fullName = portfolioData['metadata']?['fullName'] ?? 'Usuario';
    final jobTitle = portfolioData['metadata']?['jobTitle'] ?? 'Profesional';
    
    final prompt = '''
Genera una descripción profesional y atractiva (2-3 párrafos) para el portafolio de $fullName ($jobTitle).

Basándote en esta información del portafolio:
${json.encode(portfolioData)}

La descripción debe:
1. Presentar al profesional de manera convincente
2. Destacar sus habilidades clave
3. Mencionar sus proyectos más relevantes
4. Ser inspiradora y profesional
5. Estar en español

Responde ÚNICAMENTE con el texto de la descripción, sin formato JSON.
''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? 'Profesional $jobTitle con amplia experiencia en desarrollo de proyectos innovadores.';
    } catch (e) {
      return 'Profesional $jobTitle apasionado por la tecnología y el desarrollo de soluciones creativas.';
    }
  }
}
