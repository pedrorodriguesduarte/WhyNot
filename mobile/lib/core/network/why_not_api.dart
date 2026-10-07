import 'package:dio/dio.dart';
import 'package:why_not/core/network/api_client.dart';
import 'package:why_not/core/storage/token_storage.dart';
import 'package:why_not/shared/models/models.dart';

class WhyNotApi {
  WhyNotApi(this._client, this._storage);

  final ApiClient _client;
  final TokenStorage _storage;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error) {
      throw _client.asException(error);
    }
  }

  Future<UserModel> _persistAuth(Map<String, dynamic> data) async {
    final tokens = data['tokens'] as Map<String, dynamic>;
    await _storage.save(tokens['accessToken'] as String, tokens['refreshToken'] as String);
    return UserModel.fromJson(data['user'] as Map<String, dynamic>);
  }

  Future<UserModel> login(String email, String password) {
    return _guard(() async {
      final response = await _client.dio.post('/auth/login', data: {'email': email, 'password': password});
      return _persistAuth(response.data as Map<String, dynamic>);
    });
  }

  Future<UserModel> register({
    required String name,
    required String username,
    required String email,
    required String password,
    required String birthDate,
  }) {
    return _guard(() async {
      final response = await _client.dio.post('/auth/register', data: {
        'name': name,
        'username': username,
        'email': email,
        'password': password,
        'birthDate': birthDate,
      });
      return _persistAuth(response.data as Map<String, dynamic>);
    });
  }

  Future<void> logout() async {
    final refresh = await _storage.readRefresh();
    try {
      if (refresh != null) {
        await _client.dio.post('/auth/logout', data: {'refreshToken': refresh});
      }
    } catch (_) {}
    await _storage.clear();
  }

  Future<Map<String, dynamic>> forgotPassword(String email) {
    return _guard(() async {
      final response = await _client.dio.post('/auth/forgot-password', data: {'email': email});
      return response.data as Map<String, dynamic>;
    });
  }

  Future<void> resetPassword(String token, String password) {
    return _guard(() async {
      await _client.dio.post('/auth/reset-password', data: {'token': token, 'password': password});
    });
  }

  Future<UserModel> me() {
    return _guard(() async {
      final response = await _client.dio.get('/users/me');
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    });
  }

  Future<UserModel> updateProfile({String? name, String? avatarUrl, String? fcmToken}) {
    return _guard(() async {
      final response = await _client.dio.patch('/users/me', data: {
        'name': ?name,
        'avatarUrl': ?avatarUrl,
        'fcmToken': ?fcmToken,
      });
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    });
  }

  Future<List<CategoryModel>> categories() {
    return _guard(() async {
      final response = await _client.dio.get('/categories');
      return (response.data as List).map((item) => CategoryModel.fromJson(item as Map<String, dynamic>)).toList();
    });
  }

  Future<AppConfigModel> config() {
    return _guard(() async {
      final response = await _client.dio.get('/config/public');
      return AppConfigModel.fromJson(response.data as Map<String, dynamic>);
    });
  }

  Future<void> savePreferences({
    required List<String> categorySlugs,
    required int availableMinutes,
    required bool locationEnabled,
    String? difficulty,
    bool completeOnboarding = false,
  }) {
    return _guard(() async {
      await _client.dio.put('/users/me/preferences', data: {
        'categorySlugs': categorySlugs,
        'availableMinutes': availableMinutes,
        'locationEnabled': locationEnabled,
        'difficulty': difficulty,
        'completeOnboarding': completeOnboarding,
      });
    });
  }

  Future<List<MissionModel>> activeMissions() {
    return _guard(() async {
      final response = await _client.dio.get('/missions/active');
      final data = response.data as Map<String, dynamic>;
      final items = data['items'] as List? ?? (data['mission'] == null ? [] : [data['mission']]);
      return items.map((item) => MissionModel.fromJson(item as Map<String, dynamic>)).toList();
    });
  }

  Future<MissionModel?> activeMission() async {
    final items = await activeMissions();
    return items.isEmpty ? null : items.first;
  }

  Future<MissionModel> randomMission() {
    return _guard(() async {
      final response = await _client.dio.get('/missions/random');
      return MissionModel.fromJson((response.data as Map<String, dynamic>)['mission'] as Map<String, dynamic>);
    });
  }

  Future<MissionModel> requestMission({required int minutes, required String place, required String difficulty}) {
    return _guard(() async {
      final response = await _client.dio.post('/missions/request', data: {
        'minutes': minutes,
        'place': place,
        'difficulty': difficulty,
      });
      return MissionModel.fromJson((response.data as Map<String, dynamic>)['mission'] as Map<String, dynamic>);
    });
  }

  Future<Map<String, dynamic>> pendingReviews() {
    return _guard(() async {
      final response = await _client.dio.get('/missions/reviews');
      return response.data as Map<String, dynamic>;
    });
  }

  Future<void> reviewMission(String assignmentId, String decision) {
    return _guard(() async {
      await _client.dio.post('/missions/reviews/$assignmentId', data: {'decision': decision});
    });
  }

  Future<List<PublicUser>> activeMentors() {
    return _guard(() async {
      final response = await _client.dio.get('/mentor/mentors');
      return ((response.data as Map<String, dynamic>)['items'] as List)
          .map((item) => PublicUser.fromJson(item as Map<String, dynamic>))
          .toList();
    });
  }

  Future<List<MissionModel>> mentorChallenges() {
    return _guard(() async {
      final response = await _client.dio.get('/mentor/challenges');
      final data = response.data;
      final items = data is List ? data : (data as Map<String, dynamic>)['items'] as List? ?? [];
      return items.map((item) => MissionModel.fromJson(item as Map<String, dynamic>)).toList();
    });
  }

  Future<MissionModel> offerMission(String id) {
    return _guard(() async {
      final response = await _client.dio.post('/missions/$id/offer');
      return MissionModel.fromJson((response.data as Map<String, dynamic>)['mission'] as Map<String, dynamic>);
    });
  }

  Future<MissionModel> acceptMission(String id) {
    return _guard(() async {
      final response = await _client.dio.post('/missions/$id/accept');
      return MissionModel.fromJson((response.data as Map<String, dynamic>)['mission'] as Map<String, dynamic>);
    });
  }

  Future<CompletionResult> completeMission(String id, Map<String, dynamic> proof) {
    return _guard(() async {
      final response = await _client.dio.post('/missions/$id/complete', data: proof);
      return CompletionResult.fromJson(response.data as Map<String, dynamic>);
    });
  }

  Future<({List<MissionModel> items, int total})> explore({String? category, String? source, String? sort, int page = 1}) {
    return _guard(() async {
      final response = await _client.dio.get('/missions/explore', queryParameters: {
        'page': page,
        'limit': 20,
        'category': ?category,
        'source': ?source,
        'sort': ?sort,
      });
      final data = response.data as Map<String, dynamic>;
      final items = (data['items'] as List).map((item) => MissionModel.fromJson(item as Map<String, dynamic>)).toList();
      return (items: items, total: (data['total'] as num).toInt());
    });
  }

  Future<MissionModel> createMission(Map<String, dynamic> body, {bool mentor = false}) {
    return _guard(() async {
      final response = await _client.dio.post(mentor ? '/mentor/challenge' : '/missions/create', data: body);
      return MissionModel.fromJson((response.data as Map<String, dynamic>)['mission'] as Map<String, dynamic>);
    });
  }

  Future<List<PublicUser>> exploreUsers() {
    return _guard(() async {
      final response = await _client.dio.get('/users/explore');
      return ((response.data as Map<String, dynamic>)['items'] as List)
          .map((item) => PublicUser.fromJson(item as Map<String, dynamic>))
          .toList();
    });
  }

  Future<void> rateMission(String completionId, int rating) {
    return _guard(() async {
      await _client.dio.post('/missions/$completionId/rate', data: {'rating': rating});
    });
  }

  Future<List<HistoryItem>> history() {
    return _guard(() async {
      final response = await _client.dio.get('/users/me/history');
      return ((response.data as Map<String, dynamic>)['items'] as List)
          .map((item) => HistoryItem.fromJson(item as Map<String, dynamic>))
          .toList();
    });
  }

  Future<List<AchievementModel>> achievements() {
    return _guard(() async {
      final response = await _client.dio.get('/users/me/achievements');
      return (response.data as List).map((item) => AchievementModel.fromJson(item as Map<String, dynamic>)).toList();
    });
  }

  Future<List<NotificationModel>> notifications() {
    return _guard(() async {
      final response = await _client.dio.get('/notifications');
      return (response.data as List).map((item) => NotificationModel.fromJson(item as Map<String, dynamic>)).toList();
    });
  }

  Future<void> markNotificationRead(String id) {
    return _guard(() async {
      await _client.dio.patch('/notifications/$id/read');
    });
  }

  Future<Map<String, dynamic>> mentorStatus() {
    return _guard(() async {
      final response = await _client.dio.get('/mentor/status');
      return response.data as Map<String, dynamic>;
    });
  }

  Future<PaymentModel> createPayment(String type, {String? assignmentId}) {
    return _guard(() async {
      final response = await _client.dio.post('/payments/create', data: {
        'type': type,
        'assignmentId': ?assignmentId,
      });
      return PaymentModel.fromJson((response.data as Map<String, dynamic>)['payment'] as Map<String, dynamic>);
    });
  }

  Future<Map<String, dynamic>> confirmPayment(String id) {
    return _guard(() async {
      final response = await _client.dio.post('/payments/$id/confirm');
      return response.data as Map<String, dynamic>;
    });
  }

  Future<String> uploadImage(String path) => uploadMedia(path);

  Future<String> uploadMedia(String path) {
    return _guard(() async {
      final name = path.split('/').last;
      final form = FormData.fromMap({
        'file': await MultipartFile.fromFile(path, filename: name.isEmpty ? 'proof.jpg' : name),
      });
      final response = await _client.dio.post('/uploads/media', data: form);
      return (response.data as Map<String, dynamic>)['url'] as String;
    });
  }
}
