import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:modern_divination_hub/features/home/domain/models/user_profile_upsert.dart';

class UserProfileService {
  UserProfileService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<void> upsertUserProfile(UserProfileUpsert payload) async {
    final uri = Uri.https('golang-bazi-api.onrender.com', '/users/profile');
    final response = await _client.post(
      uri,
      headers: const {
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(payload.toJson()),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        'Failed to sync user profile: '
        '${response.statusCode} ${response.body}',
      );
    }
  }
}