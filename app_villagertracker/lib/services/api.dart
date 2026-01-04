import 'package:app_villagertracker/models/api_response.dart';
import 'package:app_villagertracker/models/building.dart';
import 'package:app_villagertracker/models/facilities.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/models/family_update.dart';
import 'package:app_villagertracker/models/feedback.dart';
import 'package:app_villagertracker/models/fileresponse.dart';
import 'package:app_villagertracker/models/house.dart';
import 'package:app_villagertracker/models/login.dart';
import 'package:app_villagertracker/models/materials.dart';
import 'package:app_villagertracker/models/meeting.dart';
import 'package:app_villagertracker/models/options.dart';
import 'package:app_villagertracker/models/plot_verification.dart';
import 'package:app_villagertracker/models/result_with_count.dart';
import 'package:app_villagertracker/models/villages.dart';
import 'package:app_villagertracker/services/interceptor.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:retrofit/retrofit.dart';

part 'api.g.dart';

AppLogger alogger = AppLogger();

@RestApi(baseUrl: 'https://villagerelocation.onrender.com/')
abstract class ApiClient {
  factory ApiClient(Dio dio, {String? baseUrl}) = _ApiClient;

  // NOTE: Authentication

  @POST('/register')
  Future register(@Body() LoginRequest authparams);

  @POST('/login')
  Future<ApiResponse> login(@Body() LoginRequest authparams);

  @POST('/refresh')
  Future<ApiResponse> refresh();

  // WARN: implement otp mechanisms when server is ready

  // NOTE: Meetings

  @GET('/meetings/{id}')
  Future<ApiResponse<ResultWithCount<Meeting>>> getMeetingsByVillageId(
    @Path("id") String id,
    @Query('from_date') String? fromDate,
    @Query('to_date') String? toDate,
    @Query('venue') String? searchTerm,
    @Query('heldBy') String? heldBy,
    @Query('page') int? page,
    @Query('limit') int? limit,
  );
  @GET('/meetings/heldby/{id}')
  Future<ApiResponse<List<Meeting>>> getMeetingsByHeldBy(@Path("id") String id);

  @POST('/meetings/insert')
  Future<ApiResponse<Meeting>> insertMeeting(@Body() Meeting meeting);

  @DELETE('/meetings/{id}')
  Future<ApiResponse> deleteMeeting(
    @Path("id") String id,
    @Body() Map<String, dynamic> heldBy,
  );

  @PUT('/meetings/{id}')
  Future<ApiResponse<MeetingUpdateResponse>> updateMeeting(
    @Path("id") String meetingId,
    @Body() MeetingUpdate updatedMeeting,
  );

  // NOTE: Houses
  @POST('/house/insert')
  Future<ApiResponse> insertHouse(@Body() HousePayload house);
  @PUT('/house/{plotId}')
  Future<ApiResponse> updateHouse(
    @Path('plotId') String plotId,
    @Body() HouseUpdate updatedHouse,
  );
  @DELETE('/house/{plotId}')
  Future<ApiResponse> deleteHouse(@Path('plotId') String plotId);
  @GET('/house/one/{plotId}')
  Future<ApiResponse<House>> getHouseByPlotId(@Path('plotId') String plotId);
  @GET('/house/{villageId}')
  Future<ApiResponse<ResultWithCount<House>>> getHousesByVillageId(
    @Path('villageId') String villageId,
    @Query('page') int? page,
    @Query('limit') int? limit,
    @Query('deleted') int? deleted,
    @Query('mukhiyaName') String? mukhiyaName,
    @Query('familyId') String? familyId,
    @Query('numberOfHome') int? numberOfHomes,
  );

  // NOTE: Buildings

  @GET('/buildings/{id}')
  Future<ApiResponse<ResultWithCount<Building>>> getBuildingsByVillageId(
    @Path("id") String id,
    @Query("userId") String userId,
  );

  // NOTE: Plots
  @GET('/plots/{id}')
  Future<ApiResponse<ResultWithCount<Plot>>> getPlotByVillageId(
    @Path("id") String id,
    @Query("deleted") String deleted,
    @Query("userId") String userId,
    @Query('page') int? page,
    @Query('limit') int? limit,
    @Query('name') String? name,
    @Query('typeId') String? typeId,
  );
  @GET('plots/one/{id}')
  Future<ApiResponse<Plot>> getPlotByPlotId(@Path('id') String plotId);

  @POST('/plots/insert')
  Future<ApiResponse<Plot>> insertPlot(@Body() PlotPayload newPlot);

  @PUT('/plots/{id}')
  Future<ApiResponse<PlotPayload>> updatePlot(
    @Path('id') String plotId,
    @Body() PlotPayload updatedPlot,
  );
  @DELETE('/plots/{id}')
  Future<ApiResponse<dynamic>> deletePlot(@Path('id') String plotId);

  // NOTE: Materials
  @GET('/materials')
  Future<ApiResponse<ResultWithCount<Material>>> getMaterials();
  @GET('/material_updates/{villageId}/{materialId}')
  Future<ApiResponse<ResultWithCount<MaterialVerification>>>
  getMaterialVerificationByMaterialId(
    @Path('villageId') String villageId,
    @Path('materialId') String materialId,
    @Query('type') String type,
    @Query('fromDate') String? fromDate,
    @Query('toDate') String? toDate,
    @Query('page') int? page,
    @Query('limit') int? limit,
    @Query('name') String? name,
  );
  @POST('/material_update/insert')
  Future<ApiResponse> insertMaterialVerification({
    @Body() required MaterialVerificationPayload payload,
  });
  @PUT('/material_update/{verificationId}')
  Future<ApiResponse> updateMaterialVerification({
    @Body() required MaterialVerificationUpdate update,
    @Path('verificationId') required String verificationId,
  });
  @DELETE('/material_update/{verificationId}')
  Future<ApiResponse> deleteMaterialVerification({
    @Path('verificationId') required String verificationId,
    @Body() required Map<String, dynamic> userId,
  });
  @POST('/material_update/verify')
  Future<ApiResponse> verifyMaterialVerification(
    @Body() MaterialVerificationVerification payload,
  );

  // NOTE: Facilities
  @GET('/facilities')
  Future<ApiResponse<ResultWithCount<Facility>>> getFacilities();
  @GET('/facility_verification/{villageId}/{facilityId}')
  Future<ApiResponse<ResultWithCount<FacilityVerification>>>
  getFacilityVerificationsByFacilityId(
    @Path('villageId') String villageId,
    @Path('facilityId') String facilityId,
    @Query('fromDate') String? fromDate,
    @Query('toDate') String? toDate,
    @Query('page') int? page,
    @Query('limit') int? limit,
    @Query('name') String? name,
  );
  @POST('/facility_verification/insert')
  Future<ApiResponse> insertFacilityVerification({
    @Body() required FacilityVerificationPayload payload,
  });
  @PUT('/facility_verification/{verificationId}')
  Future<ApiResponse> updateFacilityVerification({
    @Body() required FacilityVerificationUpdate update,
    @Path('verificationId') required String verificationId,
  });
  @DELETE('/facility_verification/{verificationId}')
  Future<ApiResponse> deleteFacilityVerification({
    @Path('verificationId') required String verificationId,
    @Body() required Map<String, dynamic> userId,
  });
  @POST('/facility_verification/verify')
  Future<ApiResponse> verifyFacilityVerification(
    @Body() FacilityVerificationVerification payload,
  );

  // NOTE: Plot Verification
  @GET('/field_verification/{villageId}/{id}')
  Future<ApiResponse<ResultWithCount<PlotVerification>>> getVerifications(
    @Path('villageId') String villageId,
    @Path('id') String plotId,
    @Query('homeId') String? homeId,
    @Query('currentStage') String? currentStage,
  );
  @POST('/field_verification/insert/{id}')
  Future<ApiResponse<PlotVerification>> insertPlotVerificaiton(
    @Path('id') String plotId,
    @Body() PlotVerificationPayload verification,
    @Query('homeId') String? homeId,
  );
  @PUT('/field_verification/{id1}/{id2}')
  Future<ApiResponse<dynamic>> updatePlotVerification(
    @Path('id1') String plotId,
    @Path('id2') String verificationId,
    @Body() PlotVerificationPayload verificationUpdate,
  );
  @POST('/field_verification/verify')
  Future<ApiResponse<dynamic>> verifyPlotVerification(
    @Body() PlotVerificationVerification approveordeny,
  );
  @DELETE('/field_verification/{plotId}/{verificationId}')
  Future<ApiResponse<dynamic>> deletePlotVerification(
    @Path('plotId') String plotId,
    @Path('verificationId') String verificationId,
    @Body() PlotVerificationDelete deletionBody,
  );

  // NOTE: Family
  @GET('/options')
  Future<ApiResponse<ResultWithCount<Option>>> getOptions();
  @GET('/villages/{id}/beneficiaries')
  Future<ApiResponse<List<FamilySmall>>> getBeneficiariesByVillageId(
    @Path('id') String villageId,
    @Query('optionId') String? optionId,
    @Query('mukhiyaName') String? search,
    @Query('page') int? page,
    @Query('limit') int? limit,
    @Query('havePlot') bool? havePlot,
  );
  @GET('/families/{id}')
  Future<ApiResponse<Family>> getFamily(@Path('id') String familyId);

  @GET('/updates/{id1}/{id2}')
  Future<ApiResponse<ResultWithCount<FamilyUpdate>>> getFamilyUpdates(
    @Path('id1') String villageId,
    @Path('id2') String familyId,
    @Query('userId') String userId,
    @Query('currentStage') String? currentStage,
    @Query('fromDate') String? fromDate,
    @Query('toDate') String? toDate,
  );

  @POST('/family_updates/insert/{id}')
  Future<ApiResponse<FamilyUpdate>> insertFamilyUpdate(
    @Path('id') String familyId,
    @Body() FamilyUpdatePayload update,
  );
  @POST('/member_updates/insert/{id}')
  @POST('/verification/verify')
  Future<ApiResponse<dynamic>> verifyFamilyUpdate(
    @Body() FamilyUpdateVerifyPayload verification,
  );

  @DELETE('/updates/delete')
  Future<ApiResponse<dynamic>> deleteFamilyorMemberUpdate(
    @Body() UpdateDelete deletedbody,
  );
  @PUT('/family_updates/{id1}/{id2}')
  Future<ApiResponse<dynamic>> updateFamilyUpdate(
    @Path('id1') String familyId,
    @Path('id2') String updateId,
    @Body() UpdateUpdate updatedbody,
  );
  @PUT('/member_updates/{id1}/{id2}')
  Future<ApiResponse<dynamic>> updateMemberUpdate(
    @Path('id1') String familyId,
    @Path('id2') String updateId,
    @Body() UpdateUpdate updatedbody,
  );

  // NOTE: Feedback
  @POST('/feedback')
  Future<ApiResponse> submitFeedback(@Body() FeedbackPayload feedback);
  @PUT('/feedback/{id1}/action')
  Future<ApiResponse> updateFeedback(
    @Body() FeedbackAction action,
    @Path('id1') String feedbackId,
  );
  @GET('/feedbacks/{villageId}')
  Future<ApiResponse<ResultWithCount<FeedbackShort>>> getFeedbacks(
    @Path('villageId') String villageId,
    @Query('plotId') String? plotId,
    @Query('familyId') String? familyId,
    @Query('feedbackType') String? feedbackType,
    @Query('name') String? name,
    @Query('page') int? page,
    @Query('limit') int? limit,
  );
  @GET('/feedback/{id}')
  Future<ApiResponse<FeedbackWrapper>> getFeedbackById(
    @Path('id') String feedbackId,
  );

  // NOTE: File Uploads
  @POST('/upload')
  @MultiPart()
  Future<ApiResponse> uploadFiles(@Part() Map<String, MultipartFile> files);

  @DELETE('/delete')
  Future<ApiResponse> deleteFile(@Body() Map<String, String> url);

  @POST('/access')
  Future<ApiResponse<FileResponse>> getFile(@Body() Map<String, String> s3Uri);

  // NOTE: Remainder

  @GET('/villagesId')
  Future<ApiResponse<List<Village>>> getVillages();
}

class SingletonApiClient {
  // A private static instance.
  static final SingletonApiClient _instance = SingletonApiClient._internal();

  // A single, private instance of the ApiClient.
  final ApiClient _apiClient;

  // A private constructor.
  SingletonApiClient._internal()
    : _apiClient = ApiClient(
        Dio()
          ..interceptors.addAll([
            TokenInterceptor(excluding: ['/login', '/register', '/feedback']),
            ErrorHandlerInterceptor(),
            InterceptorsWrapper(
              onResponse: (response, handler) {
                if (!kReleaseMode) {
                  alogger.i(
                    "${response.requestOptions.uri}:\n${response.data}",
                  );
                }
                handler.next(response);
              },
              onError: (error, handler) {
                if (!kReleaseMode) {
                  alogger.e(
                    "Error from ${error.requestOptions.uri}:\n${error.response?.data}",
                  );
                }
                handler.next(error);
              },
            ),
          ]),
      );

  // Factory constructor to return the instance.
  factory SingletonApiClient() {
    return _instance;
  }

  // A static getter to provide a convenient way to access the ApiClient instance.
  static ApiClient get apiClient => _instance._apiClient;
  static Future<bool> checkTokenValid() async {
    try {
      final response = await _instance._apiClient.refresh();
      return response.error == false;
    } catch (_) {
      return false;
    }
  }
}
