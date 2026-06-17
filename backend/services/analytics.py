import math

import pandas as pd
import yfinance as yf


def safe_float(value, decimals=2):
    """
    Converts numeric values to normal Python floats.
    Converts NaN, infinity, or invalid values to None.
    """
    try:
        if value is None or pd.isna(value):
            return None

        value = float(value)

        if math.isnan(value) or math.isinf(value):
            return None

        return round(value, decimals)
    except (TypeError, ValueError):
        return None


def calculate_percent_return(latest_price, old_price):
    latest_price = safe_float(latest_price)
    old_price = safe_float(old_price)

    if latest_price is None or old_price is None or old_price == 0:
        return None

    return round(((latest_price / old_price) - 1) * 100, 2)


def get_stock_analytics(ticker: str, period: str = "6mo"):
    ticker = ticker.upper().strip()

    allowed_periods = ["1mo", "3mo", "6mo", "1y", "2y", "5y"]

    if period not in allowed_periods:
        period = "6mo"

    stock = yf.Ticker(ticker)
    history = stock.history(period=period)

    if history.empty:
        return None

    history = history.reset_index()

    history = history.dropna(subset=["Close"])
    if history.empty:
        return None
    history["daily_return"] = history["Close"].pct_change()
    
    history["ma_20"] = history["Close"].rolling(window=20).mean()
    history["ma_50"] = history["Close"].rolling(window=50).mean()

    latest_close = safe_float(history["Close"].iloc[-1])

    close_7d = None
    close_30d = None

    if len(history) > 7:
        close_7d = safe_float(history["Close"].iloc[-8])

    if len(history) > 30:
        close_30d = safe_float(history["Close"].iloc[-31])

    return_7d = calculate_percent_return(latest_close, close_7d)
    return_30d = calculate_percent_return(latest_close, close_30d)

    ma_20_value = safe_float(history["ma_20"].iloc[-1])
    ma_50_value = safe_float(history["ma_50"].iloc[-1])

    volatility_value = safe_float(history["daily_return"].std() * 100)

    period_high = safe_float(history["High"].max())
    period_low = safe_float(history["Low"].min())

    insights = []

    if ma_20_value is not None and latest_close is not None:
        if latest_close > ma_20_value:
            insights.append("Price is above the 20-day moving average.")
        else:
            insights.append("Price is below the 20-day moving average.")

    if ma_20_value is not None and ma_50_value is not None:
        if ma_20_value > ma_50_value:
            insights.append("Short-term trend is stronger than the medium-term trend.")
        else:
            insights.append("Short-term trend is weaker than the medium-term trend.")

    if return_30d is not None:
        if return_30d > 0:
            insights.append(f"The stock is up {return_30d}% over the last 30 trading days.")
        elif return_30d < 0:
            insights.append(f"The stock is down {abs(return_30d)}% over the last 30 trading days.")
        else:
            insights.append("The stock is flat over the last 30 trading days.")

    if volatility_value is not None:
        if volatility_value >= 3:
            insights.append("Volatility is relatively high.")
        elif volatility_value >= 1:
            insights.append("Volatility is moderate.")
        else:
            insights.append("Volatility is relatively low.")

    if not insights:
        insights.append("Not enough data to generate strong insights for this period.")

    return {
        "ticker": ticker,
        "period": period,
        "current_price": latest_close,
        "return_7d_percent": return_7d,
        "return_30d_percent": return_30d,
        "moving_average_20": ma_20_value,
        "moving_average_50": ma_50_value,
        "volatility_percent": volatility_value,
        "period_high": period_high,
        "period_low": period_low,
        "insights": insights,
    }