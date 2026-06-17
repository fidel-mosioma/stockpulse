from fastapi import FastAPI, HTTPException
from services.market_data import get_stock_info, get_stock_history
from services.analytics import get_stock_analytics
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(
    title="StockPulse API",
    description="A stock analytics backend using Yahoo Finance data",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
    allow_credentials=True,
)


@app.get("/")
def home():
    return {
        "message": "Welcome to StockPulse API",
        "status": "running",
    }


@app.get("/health")
def health_check():
    return {
        "status": "ok",
    }
    
@app.get("/stock/{ticker}")
def stock_info(ticker: str):
    data = get_stock_info(ticker)
    
    if data is None or "error" in data:
        raise HTTPException(
            status_code=404, 
            detail=data.get("error", "Stock data not found."))
    return data

@app.get("/stock/{ticker}/history")
def stock_history(ticker: str, period: str = "6mo"):
    data = get_stock_history(ticker, period)
    
    if data is None:
        raise HTTPException(
            status_code=404, 
            detail=f"No historical data found for the ticker '{ticker.upper()}' with period '{period}'.")
    return data


@app.get ("/stock/{ticker}/analytics")
def stock_analytics(ticker: str, period: str = "6mo"):
    data = get_stock_analytics(ticker, period)
    
    if data is None:
        raise HTTPException(
            status_code=404, 
            detail=f"No analytics data found for the ticker '{ticker.upper()}' with period '{period}'.")
    return data