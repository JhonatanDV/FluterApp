import 'package:interview_ai/core/errors/failures.dart';
import 'package:interview_ai/core/utils/either.dart';
import 'package:interview_ai/features/cv_upload/domain/repositories/cv_repository.dart';

class ExtractTextFromPDFUseCase {
  final CVRepository repository;
  
  ExtractTextFromPDFUseCase(this.repository);
  
  Future<Either<Failure, String>> call(List<int> pdfBytes) {
    return repository.extractTextFromPDF(pdfBytes);
  }
}
