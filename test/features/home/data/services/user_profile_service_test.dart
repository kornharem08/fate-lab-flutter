import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:modern_divination_hub/features/home/data/services/user_profile_service.dart';
import 'package:modern_divination_hub/features/home/domain/models/user_profile_upsert.dart';

void main() {
  test('upsertUserProfile omits optional fields when unavailable', () async {
    late Uri requestedUri;
    late Map<String, dynamic> requestBody;

    final service = UserProfileService(
      client: MockClient((request) async {
        requestedUri = request.url;
        requestBody = jsonDecode(request.body) as Map<String, dynamic>;

        expect(request.method, 'POST');
        expect(
          request.headers['Content-Type'],
          'application/json; charset=UTF-8',
        );

        return http.Response('{}', 201);
      }),
    );

    await service.upsertUserProfile(
      const UserProfileUpsert(
        googleId: 'google-oauth2|123',
        email: 'user@example.com',
        displayName: 'Test User',
        imageUrls: ['https://example.com/img1.jpg'],
      ),
    );

    expect(requestedUri.scheme, 'https');
    expect(requestedUri.host, 'golang-bazi-api.onrender.com');
    expect(requestedUri.path, '/users/profile');
    expect(requestBody['googleId'], 'google-oauth2|123');
    expect(requestBody['email'], 'user@example.com');
    expect(requestBody['displayName'], 'Test User');
    expect(requestBody['imageUrls'], ['https://example.com/img1.jpg']);
    expect(requestBody.containsKey('birthDate'), isFalse);
    expect(requestBody.containsKey('birthTime'), isFalse);
    expect(requestBody.containsKey('lat'), isFalse);
    expect(requestBody.containsKey('lng'), isFalse);
    expect(requestBody.containsKey('address'), isFalse);
  });
}