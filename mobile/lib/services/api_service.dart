import 'dart:convert';
import '../models/stock_price.dart';
import 'package:http/http.dart' as http;

import '../models/stock_analytics.dart';
import '../models/stock_info.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000';

  String normalizeTicker(String ticker) {
    String cleanTicker = ticker.trim().toUpperCase();

    // Convert forex pairs like USD/JPY, EUR/USD, GBP/USD
    // into Yahoo Finance format: USDJPY=X, EURUSD=X, GBPUSD=X
    if (cleanTicker.contains('/')) {
      final parts = cleanTicker.split('/');

      if (parts.length == 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
        return '${parts[0]}${parts[1]}=X';
      }
    }

    return cleanTicker;
  }

  Future<StockInfo> fetchStockInfo(String ticker) async {
    final cleanTicker = normalizeTicker(ticker);
    final encodedTicker = Uri.encodeComponent(cleanTicker);
    final uri = Uri.parse('$baseUrl/stock/$encodedTicker');

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Could not fetch stock info for $cleanTicker');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return StockInfo.fromJson(json);
  }

  Future<StockAnalytics> fetchStockAnalytics(
    String ticker, {
    String period = '6mo',
  }) async {
    final cleanTicker = normalizeTicker(ticker);
    final encodedTicker = Uri.encodeComponent(cleanTicker);

    final uri = Uri.parse(
      '$baseUrl/stock/$encodedTicker/analytics?period=$period',
    );

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Could not fetch stock analytics for $cleanTicker');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return StockAnalytics.fromJson(json);
  }

  Future<List<StockPrice>> fetchStockPrices(String ticker, {String period = '6mo'}) async {
    final cleanTicker = normalizeTicker(ticker);
    final encodedTicker = Uri.encodeComponent(cleanTicker);

    final uri = Uri.parse(
      '$baseUrl/stock/$encodedTicker/prices?period=$period',
    );

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Could not fetch stock prices for $cleanTicker');
    }

    final jsonList = jsonDecode(response.body) as List;
    return jsonList.map((json) => StockPrice.fromJson(json)).toList();
  }
  Future<List<StockPrice>> fetchStockHistory(
  String ticker, {
  String period = '6mo',
}) async {
  final cleanTicker = normalizeTicker(ticker);
  final encodedTicker = Uri.encodeComponent(cleanTicker);

  final uri = Uri.parse(
    '$baseUrl/stock/$encodedTicker/history?period=$period',
  );

  final response = await http.get(uri);

  if (response.statusCode != 200) {
    throw Exception('Could not fetch stock history for $cleanTicker');
  }

  final json = jsonDecode(response.body) as Map<String, dynamic>;
  final prices = json['prices'] as List<dynamic>;

  return prices
      .map((item) => StockPrice.fromJson(item as Map<String, dynamic>))
      .toList();
}
}