import 'package:dartz/dartz.dart';
import 'package:nudge/core/dio_provider/api_response.dart';
import 'package:nudge/core/dio_provider/dio_api_client.dart';
import 'package:nudge/core/extension/extensions.dart';
import 'package:nudge/features/profile/data/services/profile_service.dart';

class UserProfileRemoteSource {
  UserProfileRemoteSource(this._client);

  final DioApiClient _client;
  final ProfileService _profileService = ProfileService();

  Future<Either<AppError, String>> fetchData({CancelToken? cancelToken}) async {
    try {
      final response = await _client.get(
        AppEndpoints.baseUrl,
        cancelToken: cancelToken,
      );
      return right(response['message']);
    } catch (e) {
      if (e is ApiErrorResponse) {
        return left(e);
      } else {
        return left(InternalAppError(message: e.toString()));
      }
    }
  }

  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      return await _profileService.getUserProfile(userId);
    } catch (e) {
      print('Error getting user profile: $e');
      return null;
    }
  }
}
