import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:rentledg/config/app_config.dart';
import 'package:rentledg/services/token_storage.dart';

class RentOverview {
  const RentOverview({required this.collected, required this.pending});

  factory RentOverview.fromJson(Map<String, dynamic> json) {
    final monthlyOverview = json['monthlyRentOverview'];
    if (monthlyOverview is! Map<String, dynamic>) {
      throw const FormatException('Invalid rent overview payload');
    }

    return RentOverview(
      collected: (monthlyOverview['collected'] as num?)?.toDouble() ?? 0,
      pending: (monthlyOverview['pending'] as num?)?.toDouble() ?? 0,
    );
  }

  final double collected;
  final double pending;
}

class RentOverviewService {
  RentOverviewService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<RentOverview> fetchOverview({required String userId}) async {
    final uri = Uri.parse('${AppConfig.baseUrl}/user/rent_overview')
        .replace(queryParameters: {'user_id': userId});

    final jwt = await TokenStorage.instance.readJwt();
    final response = await _client.get(
      uri,
      headers: {
        if (jwt != null && jwt.isNotEmpty) 'Authorization': 'Bearer $jwt',
      },
    ).timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('Failed to load rent overview: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid rent overview response');
    }

    return RentOverview.fromJson(decoded);
  }
}
