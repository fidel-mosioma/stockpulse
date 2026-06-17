import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/stock_price.dart';

class PriceChart extends StatelessWidget {
  final List<StockPrice> prices;

  const PriceChart({
    super.key,
    required this.prices,
  });

  @override
  Widget build(BuildContext context) {
    final validPrices = prices.where((price) {
      return price.close.isFinite && price.close > 0;
    }).toList();

    if (validPrices.length < 2) {
      return const SizedBox(
        height: 260,
        child: Center(
          child: Text('Not enough price data available.'),
        ),
      );
    }

    final spots = <FlSpot>[];

    for (int i = 0; i < validPrices.length; i++) {
      spots.add(
        FlSpot(
          i.toDouble(),
          validPrices[i].close,
        ),
      );
    }

    final closeValues = validPrices.map((price) => price.close).toList();

    final minClose = closeValues.reduce((a, b) => a < b ? a : b);
    final maxClose = closeValues.reduce((a, b) => a > b ? a : b);

    double range = maxClose - minClose;

    if (range <= 0) {
      range = maxClose == 0 ? 1 : maxClose * 0.05;
    }

    final padding = range * 0.12;
    final chartMinY = minClose - padding;
    final chartMaxY = maxClose + padding;

    double horizontalInterval = (chartMaxY - chartMinY) / 4;

    if (horizontalInterval <= 0 || !horizontalInterval.isFinite) {
      horizontalInterval = 1;
    }

    double bottomInterval = validPrices.length / 4;

    if (bottomInterval < 1 || !bottomInterval.isFinite) {
      bottomInterval = 1;
    }

    return SizedBox(
      height: 260,
      child: LineChart(
        LineChartData(
          minY: chartMinY,
          maxY: chartMaxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: horizontalInterval,
            getDrawingHorizontalLine: (value) {
              return const FlLine(
                color: Color(0xFFE5E7EB),
                strokeWidth: 1,
              );
            },
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 52,
                interval: horizontalInterval,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toStringAsFixed(0),
                    style: const TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 11,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: bottomInterval,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();

                  if (index < 0 || index >= validPrices.length) {
                    return const SizedBox.shrink();
                  }

                  final date = validPrices[index].date;

                  return Text(
                    '${date.month}/${date.day}',
                    style: const TextStyle(
                      color: Color(0xFF6B7280),
                      fontSize: 11,
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(
            show: false,
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              barWidth: 3,
              color: const Color(0xFF43A047),
              dotData: const FlDotData(
                show: false,
              ),
              belowBarData: BarAreaData(
                show: true,
                color: const Color(0xFF43A047).withOpacity(0.12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}