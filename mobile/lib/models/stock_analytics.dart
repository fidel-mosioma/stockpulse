class StockAnalytics {
  final String ticker;
  final String period;
  final double? currentPrice;
  final double? return7dPercent;
  final double? return30dPercent;
  final double? movingAverage20;
  final double? movingAverage50;
  final double? volatilityPercent;
  final double? periodHigh;
  final double? periodLow;
  final List<String> insights;

  StockAnalytics({
    required this.ticker,
    required this.period,
    this.currentPrice,
    this.return7dPercent,
    this.return30dPercent,
    this.movingAverage20,
    this.movingAverage50,
    this.volatilityPercent,
    this.periodHigh,
    this.periodLow,
    required this.insights,
  });

  factory StockAnalytics.fromJson(Map<String, dynamic> json) {
    return StockAnalytics(
      ticker: json['ticker'] ?? '',
      period: json['period'] ?? '',
      currentPrice: json['current_price'] == null
          ? null
          : (json['current_price'] as num).toDouble(),
      return7dPercent: json['return_7d_percent'] == null
          ? null
          : (json['return_7d_percent'] as num).toDouble(),
      return30dPercent: json['return_30d_percent'] == null
          ? null
          : (json['return_30d_percent'] as num).toDouble(),
      movingAverage20: json['moving_average_20'] == null
          ? null
          : (json['moving_average_20'] as num).toDouble(),
      movingAverage50: json['moving_average_50'] == null
          ? null
          : (json['moving_average_50'] as num).toDouble(),
      volatilityPercent: json['volatility_percent'] == null
          ? null
          : (json['volatility_percent'] as num).toDouble(),
      periodHigh: json['period_high'] == null
          ? null
          : (json['period_high'] as num).toDouble(),
      periodLow: json['period_low'] == null
          ? null
          : (json['period_low'] as num).toDouble(),
      insights: List<String>.from(json['insights'] ?? []),
    );
  }
}