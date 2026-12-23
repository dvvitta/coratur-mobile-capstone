import '../models/progress_summary.dart';

abstract interface class ProgressRepository {
  Future<ProgressSummary> fetchSummary();
}
