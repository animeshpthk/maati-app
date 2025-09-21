import 'package:app_villagertracker/models/api_response.dart';
import 'package:app_villagertracker/models/meeting.dart';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'api.g.dart';

@RestApi(baseUrl: 'https://villagerelocation.onrender.com/')
abstract class ApiClient {
  factory ApiClient(Dio dio, {String? baseUrl}) = _ApiClient;

  @GET('/meetings/{id}')
  Future<ApiResponse<List<Meeting>>> getMeetingsByVillageId(
    @Path("id") String id,
  );
}

class SingletonApiClient {
  // A private static instance.
  static final SingletonApiClient _instance = SingletonApiClient._internal();

  // A private constructor.
  SingletonApiClient._internal();

  // Factory constructor to return the instance.
  factory SingletonApiClient() {
    return _instance;
  }

  // A single, private instance of the ApiClient.
  static final ApiClient _apiClient = ApiClient(Dio());

  // A static getter to provide a convenient way to access the ApiClient instance.
  static ApiClient get apiClient => _apiClient;
}
