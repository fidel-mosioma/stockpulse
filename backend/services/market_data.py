
import yfinance as yf 
import math

def get_stock_info(ticker: str):
    ticker = ticker.upper().strip()
    
    stock = yf.Ticker(ticker)
    info = stock.info
    
    if not info or info.get("quoteType") is None:
        return {"error": "Invalid ticker symbol or no data available."}
    
    return {
        "ticker": ticker,
        "company_name": info.get("longName", "N/A"),
        "short_name": info.get("shortName", "N/A"),
        "current_price": info.get("currentPrice") or info.get("regularMarketPrice"),
        "currency": info.get("currency"),
        "exchange": info.get("exchange"),
        "market_cap": info.get("marketCap"),
        "sector": info.get("sector"),
        "industry": info.get("industry"),
        "website": info.get("website"),
        "summary": info.get("longBusinessSummary"),
    }
    


def safe_float(value):
    try:
        if value is None:
            return None

        value = float(value)

        if math.isnan(value) or math.isinf(value):
            return None

        return round(value, 2)
    except (TypeError, ValueError):
        return None


def get_stock_history(ticker: str, period: str = "6mo"):
    ticker = ticker.upper().strip()

    allowed_periods = ["1mo", "3mo", "6mo", "1y", "2y", "5y"]

    if period not in allowed_periods:
        period = "6mo"

    stock = yf.Ticker(ticker)
    history = stock.history(period=period)

    if history.empty:
        return None

    history = history.reset_index()

    # Keep only rows with valid OHLC prices
    history = history.dropna(subset=["Open", "High", "Low", "Close"])

    if history.empty:
        return None

    records = []

    for _, row in history.iterrows():
        open_price = safe_float(row["Open"])
        high_price = safe_float(row["High"])
        low_price = safe_float(row["Low"])
        close_price = safe_float(row["Close"])

        if None in [open_price, high_price, low_price, close_price]:
            continue

        records.append({
            "date": row["Date"].strftime("%Y-%m-%d"),
            "open": open_price,
            "high": high_price,
            "low": low_price,
            "close": close_price,
            "volume": int(row["Volume"]) if not math.isnan(float(row["Volume"])) else 0,
        })

    if not records:
        return None

    return {
        "ticker": ticker,
        "period": period,
        "count": len(records),
        "prices": records,
    }