import '../../../Core/api/endpoints.dart';
import '../../../Core/api/http_manager.dart';
import '../domain/dashboard_repository.dart';
import '../domain/dashboard_summary.dart';

class RemoteDashboardRepository implements DashboardRepository {
  RemoteDashboardRepository(this._http);
  final HttpManager _http;

  @override
  Future<DashboardSummary> loadSummary() async => DashboardSummary.fromJson(await _http.postFunction(Endpoints.dashboard));
}
