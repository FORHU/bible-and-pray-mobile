import '../../../app/api/api_client.dart';
import 'home_repository.dart';

/// Home's counts from bible-and-pray-api: `GET /v1/home/stats`, which answers
/// `{voicesTotal, requestsToday, prayersTotal}` inside the usual `{message}` envelope.
///
/// The server counts rows; this only reads them. Nothing here adds up a page of the wall or the
/// feed, so paging and filters on other screens cannot move these numbers.
class ApiHomeRepository implements HomeRepository {
  ApiHomeRepository(this._client);

  final ApiClient _client;

  @override
  Future<HomeStats> fetchStats() async {
    final body = await _client.get('/v1/home/stats', auth: true);
    return HomeStats.fromJson(body is Map<String, dynamic> ? body : <String, dynamic>{});
  }
}
