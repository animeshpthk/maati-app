import 'package:app_villagertracker/models/api_response.dart';
import 'package:app_villagertracker/models/meeting.dart';
import 'package:app_villagertracker/services/interceptor.dart';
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

  @POST('/meetings/insert')
  Future<ApiResponse<Meeting>> insertMeeting(@Body() Meeting meeting);
}

class SingletonApiClient {
  // A private static instance.
  static final SingletonApiClient _instance = SingletonApiClient._internal();

  // A single, private instance of the ApiClient.
  final ApiClient _apiClient;

  // A private constructor.
  SingletonApiClient._internal()
    : _apiClient = ApiClient(
        Dio()..interceptors.add(ErrorHandlerInterceptor()),
      );

  // Factory constructor to return the instance.
  factory SingletonApiClient() {
    return _instance;
  }

  // A static getter to provide a convenient way to access the ApiClient instance.
  static ApiClient get apiClient => _instance._apiClient;
}
