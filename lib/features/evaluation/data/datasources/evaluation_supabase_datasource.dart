import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:interview_ai/features/evaluation/data/models/evaluation_model.dart';

class EvaluationSupabaseDatasource {
  final SupabaseClient _supabase;

  EvaluationSupabaseDatasource(this._supabase);

  Future<EvaluationModel> saveEvaluation(EvaluationModel evaluation) async {
    final response = await _supabase
        .from('evaluations')
        .insert(evaluation.toJson())
        .select()
        .single();

    return EvaluationModel.fromJson(response);
  }

  Future<EvaluationModel?> getEvaluationByInterviewId(String interviewId) async {
    final response = await _supabase
        .from('evaluations')
        .select()
        .eq('interview_id', interviewId)
        .maybeSingle();

    if (response == null) return null;
    return EvaluationModel.fromJson(response);
  }
}
