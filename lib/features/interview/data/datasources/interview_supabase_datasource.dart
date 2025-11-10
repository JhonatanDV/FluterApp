import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:interview_ai/features/interview/data/models/interview_model.dart';

class InterviewSupabaseDatasource {
  final SupabaseClient _supabase;

  InterviewSupabaseDatasource(this._supabase);

  Future<InterviewModel> saveInterview(InterviewModel interview) async {
    final json = interview.toJson();
    // Convert questions and messages to JSON
    json['questions'] = interview.questions.map((q) => {
      'id': q.id,
      'text': q.text,
      'type': q.type.name,
      'options': q.options,
    }).toList();

    json['messages'] = interview.messages.map((m) => {
      'id': m.id,
      'text': m.text,
      'is_user': m.isUser,
      'timestamp': m.timestamp.toIso8601String(),
      'feedback': m.feedback,
    }).toList();

    // Convert enum to database format
    json['status'] = interview.status.name.replaceAll('inProgress', 'in_progress');

    final response = await _supabase
        .from('interviews')
        .insert(json)
        .select()
        .single();

    return InterviewModel.fromJson(response);
  }

  Future<InterviewModel?> getInterview(String id) async {
    final response = await _supabase
        .from('interviews')
        .select()
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;
    return InterviewModel.fromJson(response);
  }

  Future<List<InterviewModel>> getAllInterviews(String userId) async {
    final response = await _supabase
        .from('interviews')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return response.map<InterviewModel>((json) => InterviewModel.fromJson(json)).toList();
  }

  Future<InterviewModel> updateInterview(InterviewModel interview) async {
    final json = interview.toJson();
    // Convert questions and messages to JSON
    json['questions'] = interview.questions.map((q) => {
      'id': q.id,
      'text': q.text,
      'type': q.type.name,
      'options': q.options,
    }).toList();

    json['messages'] = interview.messages.map((m) => {
      'id': m.id,
      'text': m.text,
      'is_user': m.isUser,
      'timestamp': m.timestamp.toIso8601String(),
      'feedback': m.feedback,
    }).toList();

    // Convert enum to database format
    json['status'] = interview.status.name.replaceAll('inProgress', 'in_progress');

    final response = await _supabase
        .from('interviews')
        .update(json)
        .eq('id', interview.id)
        .select()
        .single();

    return InterviewModel.fromJson(response);
  }
}
