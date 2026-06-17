import 'package:flutter/material.dart';

import 'models/stock_info.dart';
import 'models/stock_analytics.dart';
import 'models/stock_price.dart';
import 'services/api_service.dart';
import 'widgets/metric_card.dart';
import 'widgets/price_chart.dart';

void main() {
  runApp(const StockPulseApp());
}

class StockPulseApp extends StatelessWidget {
  const StockPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StockPulse',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4CAF50),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFE8F3EA),
          foregroundColor: Color(0xFF1F2937),
          centerTitle: true,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 1,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFD6E4D8)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xFF66BB6A),
              width: 1.5,
            ),
          ),
          labelStyle: const TextStyle(color: Color(0xFF4B5563)),
          hintStyle: const TextStyle(color: Color(0xFF9CA3AF)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF66BB6A),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ),
        textTheme: const TextTheme(
          headlineSmall: TextStyle(
            color: Color(0xFF111827),
            fontWeight: FontWeight.w700,
          ),
          headlineMedium: TextStyle(
            color: Color(0xFF111827),
            fontWeight: FontWeight.w700,
          ),
          titleLarge: TextStyle(
            color: Color(0xFF111827),
            fontWeight: FontWeight.w700,
          ),
          titleMedium: TextStyle(
            color: Color(0xFF374151),
            fontWeight: FontWeight.w600,
          ),
          bodyMedium: TextStyle(
            color: Color(0xFF374151),
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();

  final TextEditingController _tickerController = TextEditingController(
    text: 'AAPL',
  );

  bool _isLoading = false;
  String? _error;
  StockInfo? _stockInfo;
  StockAnalytics? _analytics;
  List<StockPrice> _prices = [];

  Future<void> searchStock() async {
    final ticker = _tickerController.text.trim().toUpperCase();

    if (ticker.isEmpty) {
      setState(() {
        _error = 'Please enter a stock ticker.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
      _stockInfo = null;
      _analytics = null;
      _prices = [];
    });

    try {
      final results = await Future.wait([
        _apiService.fetchStockInfo(ticker),
        _apiService.fetchStockAnalytics(ticker),
        _apiService.fetchStockHistory(ticker),
      ]);

      setState(() {
        _stockInfo = results[0] as StockInfo;
        _analytics = results[1] as StockAnalytics;
        _prices = results[2] as List<StockPrice>;
      });
    } catch (e) {
      setState(() {
        _error = 'Something went wrong: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String formatMoney(double? value, String? currency) {
    if (value == null) return 'N/A';
    return '${currency ?? ''} ${value.toStringAsFixed(2)}';
  }

  String formatPercent(double? value) {
    if (value == null) return 'N/A';
    return '${value.toStringAsFixed(2)}%';
  }

  String formatNumber(num? value) {
    if (value == null) return 'N/A';

    if (value >= 1000000000000) {
      return '${(value / 1000000000000).toStringAsFixed(2)}T';
    }

    if (value >= 1000000000) {
      return '${(value / 1000000000).toStringAsFixed(2)}B';
    }

    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(2)}M';
    }

    return value.toString();
  }

  Color returnColor(double? value) {
    if (value == null) return const Color(0xFF374151);
    if (value > 0) return const Color(0xFF16A34A);
    if (value < 0) return const Color(0xFFDC2626);
    return const Color(0xFF374151);
  }

  @override
  void dispose() {
    _tickerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stock = _stockInfo;
    final analytics = _analytics;

    return Scaffold(
      appBar: AppBar(
        title: const Text('StockPulse'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _tickerController,
                textCapitalization: TextCapitalization.characters,
                style: const TextStyle(color: Color(0xFF111827)),
                decoration: const InputDecoration(
                  labelText: 'Enter ticker',
                  hintText: 'AAPL, TSLA, NVDA',
                  prefixIcon: Icon(Icons.search),
                ),
                onSubmitted: (_) => searchStock(),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isLoading ? null : searchStock,
                  icon: const Icon(Icons.search),
                  label: const Text('Search Stock'),
                ),
              ),
              const SizedBox(height: 20),

              if (_isLoading) const CircularProgressIndicator(),

              if (_error != null)
                Card(
                  color: const Color(0xFFFFEBEE),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Color(0xFFDC2626),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _error!,
                            style: const TextStyle(
                              color: Color(0xFF991B1B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              if (stock != null && analytics != null)
                Expanded(
                  child: ListView(
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                stock.companyName,
                                style:
                                    Theme.of(context).textTheme.headlineSmall,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${stock.ticker} • ${stock.exchange ?? 'N/A'}',
                                style:
                                    Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 18),
                              Text(
                                formatMoney(
                                  analytics.currentPrice ?? stock.currentPrice,
                                  stock.currency,
                                ),
                                style:
                                    Theme.of(context).textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${stock.sector ?? 'Unknown sector'} • ${stock.industry ?? 'Unknown industry'}',
                                style: const TextStyle(
                                  color: Color(0xFF4B5563),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Price History',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 16),
                              PriceChart(prices: _prices),
                            ],
                          ),
                        ),
                      ),

                      MetricCard(
                        title: '7-Day Return',
                        value: formatPercent(analytics.return7dPercent),
                        icon: Icons.trending_up,
                        valueColor: returnColor(analytics.return7dPercent),
                      ),
                      MetricCard(
                        title: '30-Day Return',
                        value: formatPercent(analytics.return30dPercent),
                        icon: Icons.show_chart,
                        valueColor: returnColor(analytics.return30dPercent),
                      ),
                      MetricCard(
                        title: '20-Day Moving Average',
                        value: formatMoney(
                          analytics.movingAverage20,
                          stock.currency,
                        ),
                        icon: Icons.timeline,
                      ),
                      MetricCard(
                        title: '50-Day Moving Average',
                        value: formatMoney(
                          analytics.movingAverage50,
                          stock.currency,
                        ),
                        icon: Icons.timeline,
                      ),
                      MetricCard(
                        title: 'Volatility',
                        value: formatPercent(analytics.volatilityPercent),
                        icon: Icons.speed,
                      ),
                      MetricCard(
                        title: 'Period High',
                        value:
                            formatMoney(analytics.periodHigh, stock.currency),
                        icon: Icons.arrow_upward,
                      ),
                      MetricCard(
                        title: 'Period Low',
                        value:
                            formatMoney(analytics.periodLow, stock.currency),
                        icon: Icons.arrow_downward,
                      ),
                      MetricCard(
                        title: 'Market Cap',
                        value: formatNumber(stock.marketCap),
                        icon: Icons.business,
                      ),

                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Insights',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 12),
                              for (final insight in analytics.insights)
                                Padding(
                                  padding:
                                      const EdgeInsets.only(bottom: 10),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.check_circle,
                                        size: 18,
                                        color: Color(0xFF43A047),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          insight,
                                          style: const TextStyle(
                                            color: Color(0xFF374151),
                                            height: 1.4,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),

                      if (stock.summary != null)
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Company Summary',
                                  style:
                                      Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  stock.summary!,
                                  style: const TextStyle(
                                    color: Color(0xFF374151),
                                    height: 1.45,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}