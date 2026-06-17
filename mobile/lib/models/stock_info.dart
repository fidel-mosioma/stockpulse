class StockInfo {
  final String ticker;
  final String companyName;
  final String? shortName;
  final double? currentPrice;
  final String? currency;
  final String? exchange;
  final int? marketCap;
  final String? sector;
  final String? industry;
  final String? website;
  final String? summary;

  StockInfo({
    required this.ticker,
    required this.companyName,
    this.shortName,
    this.currentPrice,
    this.currency,
    this.exchange,
    this.marketCap,
    this.sector,
    this.industry,
    this.website,
    this.summary,
  });

  factory StockInfo.fromJson(Map<String, dynamic> json) {
    return StockInfo(
      ticker: json['ticker'] ?? '',
      companyName: json['company_name'] ?? json['short_name'] ?? 'Unknown Company',
      shortName: json['short_name'],
      currentPrice: json['current_price'] != null
          ? (json['current_price'] as num).toDouble()
          : null,
      currency: json['currency'],
      exchange: json['exchange'],
      marketCap: json['market_cap'] != null
          ? (json['market_cap'] as num).toInt()
          : null,
      sector: json['sector'],
      industry: json['industry'],
      website: json['website'],
      summary: json['summary'],
    );
  }
}