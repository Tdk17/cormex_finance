import 'package:signals/signals.dart';
import '../domain/dashboard_repository.dart';
import '../domain/dashboard_summary.dart';

class DashboardController {
  DashboardController(this._repository);
  final DashboardRepository _repository;
  final summary = signal<DashboardSummary?>(null);
  final loading = signal(false);
  final errorMessage = signal<String?>(null);

  Future<void> load() async {
    if (loading.value) return;
    loading.value = true;
    errorMessage.value = null;
    try {
      summary.value = await _repository.loadSummary();
    } catch (_) {
      errorMessage.value = 'Não foi possível carregar os indicadores. Tente novamente.';
    } finally {
      loading.value = false;
    }
  }
}
