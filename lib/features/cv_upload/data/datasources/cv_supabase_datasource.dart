import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:interview_ai/features/cv_upload/data/models/cv_model.dart';

class CVSupabaseDatasource {
  final SupabaseClient _supabase;

  CVSupabaseDatasource(this._supabase);

  Future<CVModel> saveCV(CVModel cv) async {
    final response = await _supabase
        .from('cvs')
        .insert(cv.toJson())
        .select()
        .single();

    return CVModel.fromJson(response);
  }

  Future<CVModel?> getLatestCV(String userId) async {
    final response = await _supabase
        .from('cvs')
        .select()
        .eq('user_id', userId)
        .order('uploaded_at', ascending: false)
        .limit(1)
        .maybeSingle();

    if (response == null) return null;
    return CVModel.fromJson(response);
  }

  Future<List<CVModel>> getAllCVs(String userId) async {
    final response = await _supabase
        .from('cvs')
        .select()
        .eq('user_id', userId)
        .order('uploaded_at', ascending: false);

    return response.map<CVModel>((json) => CVModel.fromJson(json)).toList();
  }
}
