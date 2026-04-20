import 'dart:convert';

import 'package:http/http.dart' as http;

class HomeContentService {
  HomeContentService({
    http.Client? client,
    String? longdoApiKey,
  })  : _client = client ?? http.Client(),
        _longdoApiKey = longdoApiKey ??
            const String.fromEnvironment(
              'LONGDO_MAP_API_KEY',
              defaultValue: '6bbbc5d9eacb18a72660fbfbc16d3b57',
            );

  final http.Client _client;
  final String _longdoApiKey;

  Future<Map<String, Object>> fetchHomeContentRaw() async {
    return const {
      'hasCompletedBaziProfile': false,
      'menuFeatures': [
        {
          'type': 'bazi',
          'title': 'ดูดวง Bazi',
          'subtitle': 'METAPHYSICS',
          'icon': 'auto_awesome_rounded',
          'backgroundColor': 0xFF000000,
          'foregroundColor': 0xFFFFFFFF,
          'imagePath': 'assets/stitch/modern_divination_hub/menu_bazi.jpg',
          'isEmphasized': true,
        },
        {
          'type': 'tarot',
          'title': 'ดูไพ่ทาโร่',
          'subtitle': 'DIVINATION',
          'icon': 'style_rounded',
          'backgroundColor': 0xFFFFFFFF,
          'foregroundColor': 0xFF000000,
          'imagePath': 'assets/stitch/modern_divination_hub/menu_tarot.jpg',
          'isEmphasized': false,
        },
      ],
      'articles': [
        {
          'title': 'เคล็ดลับการจัดโต๊ะทำงานตามหลักฮวงจุ้ยปี 2567',
          'relativeTime': '2 HOURS AGO',
          'imagePath': 'assets/stitch/modern_divination_hub/article_feng_shui.jpg',
        },
        {
          'title': 'ความหมายของไพ่ The High Priestess ในเรื่องความรัก',
          'relativeTime': '5 HOURS AGO',
          'imagePath': 'assets/stitch/modern_divination_hub/article_tarot_love.jpg',
        },
        {
          'title': 'เช็กดวงรายสัปดาห์ 12 ราศี ใครจะรุ่งใครจะร่วง',
          'relativeTime': 'YESTERDAY',
          'imagePath': 'assets/stitch/modern_divination_hub/article_weekly_horoscope.jpg',
        },
      ],
    };
  }

  Future<void> saveBaziProfileRaw(Map<String, Object> payload) async {
    if (payload['birthPlace'] == null) {
      throw ArgumentError('birthPlace is required');
    }
  }

  Future<List<Map<String, Object>>> fetchPlaceSuggestionsRaw(String query) async {
    final normalizedQuery = query.trim();
    if (normalizedQuery.isEmpty) {
      return const [];
    }
    if (_longdoApiKey.isEmpty) {
      throw Exception('Missing LONGDO_MAP_API_KEY');
    }

    final uri = Uri.https(
      'search.longdo.com',
      '/mapsearch/json/search',
      {
        'keyword': normalizedQuery,
        'limit': '8',
        'key': _longdoApiKey,
      },
    );

    final response = await _client.get(uri);
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to fetch place suggestions');
    }

    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    final results = (payload['data'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();

    return results
        .map((result) {
          final lat = (result['lat'] as num?)?.toDouble();
          final lng = (result['lon'] as num?)?.toDouble();
          final name = result['name'] as String?;
          final address = result['address'] as String?;
          final description = [
            if (name != null && name.isNotEmpty) name,
            if (address != null && address.isNotEmpty) address,
          ].join(' - ');

          if (lat == null || lng == null || description.isEmpty) {
            return null;
          }

          return {
            'description': description,
            'latitude': lat,
            'longitude': lng,
          };
        })
        .whereType<Map<String, Object>>()
        .toList(growable: false);
  }
}