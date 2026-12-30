"""Simulates the data for the fund report. All companies, prices and weights are fictional.

Run from the project folder:  python scripts/simulate_data.py
Requires numpy and pandas. The seed is fixed, so the same numpy version gives the same files.
"""
from pathlib import Path

import numpy as np
import pandas as pd

DATA = Path(__file__).resolve().parent.parent / "data"
rng = np.random.default_rng(2026)

# ticker: (start price, start weight, beta, annual stock-specific volatility)
STOCKS = {
    "NORDVIND": (182.0, 0.16, 1.25, 0.20),
    "HAVBIO": (640.0, 0.16, 0.75, 0.20),
    "FJORDBANK": (145.0, 0.14, 1.10, 0.14),
    "SKIBSFART": (890.0, 0.12, 1.30, 0.20),
    "BRYGHUS": (415.0, 0.12, 0.60, 0.12),
    "MEDICO": (720.0, 0.12, 0.85, 0.18),
    "BYGGEGRUPPE": (238.0, 0.10, 1.15, 0.17),
    "FORSYNING": (96.0, 0.08, 0.50, 0.12),
}
dates = pd.date_range("2023-10-31", "2026-11-30", freq="ME")  # 38 price dates
n = len(dates) - 1

# Risk-free rate p.a. at month end. Applies to the following month. Fictional path.
rate = np.round(np.linspace(0.035, 0.018, n + 1) / 0.0025) * 0.0025

# Market and stock returns (dividends are reinvested in the prices)
market = 0.006 + 0.14 / np.sqrt(12) * rng.standard_normal(n)
start, weight0, beta, vol = (np.array(x) for x in zip(*STOCKS.values()))
rf = rate[:-1] / 12
returns = rf[:, None] + beta * (market - rf)[:, None] + vol / np.sqrt(12) * rng.standard_normal((n, len(beta)))

price = np.round(start * np.vstack([np.ones(len(beta)), np.cumprod(1 + returns, axis=0)]), 2)
index = np.round(1000 * np.concatenate([[1], np.cumprod(1 + market)]), 2)

# Month-end weights: drift with prices and are reset to the start weights every December
weight = [weight0]
for t in range(1, n + 1):
    w = weight[-1] * price[t] / price[t - 1]
    weight.append(weight0 if dates[t].month == 12 else w / w.sum())
weight = np.round(weight, 4)
weight[:, 0] += 1 - weight.sum(axis=1)  # rounding goes into the first stock, so the sum is 100%


def long_format(matrix, name, decimals):
    df = pd.DataFrame(matrix, index=dates.strftime("%Y-%m-%d"), columns=list(STOCKS))
    df = df.rename_axis("date").reset_index().melt("date", var_name="ticker", value_name=name)
    df[name] = df[name].map(lambda x: f"{x:.{decimals}f}")
    return df.sort_values(["date", "ticker"], ignore_index=True)


prices = long_format(price, "price", 2)
holdings = long_format(weight, "weight", 4)
benchmark = pd.DataFrame({
    "date": dates.strftime("%Y-%m-%d"),
    "index": [f"{x:.2f}" for x in index],
    "rate_pa": [f"{x:.4f}" for x in rate],
})

# Four deliberate errors for the checks sheet to catch
corrections = []


def plant_error(df, source, column, date, ticker, error, reason):
    i = df.index[(df.date == date) & (df.ticker == ticker)][0]
    corrections.append((source, date, ticker, df.at[i, column], reason))
    df.at[i, column] = error(df.at[i, column])


plant_error(prices, "prices", "price", "2024-08-31", "MEDICO", lambda x: "", "Missing price")
plant_error(prices, "prices", "price", "2025-05-31", "BRYGHUS", lambda x: f"{float(x) * 10:.2f}", "Decimal error in price")
plant_error(holdings, "holdings", "weight", "2026-02-28", "FJORDBANK",
            lambda x: f"{float(x) - 0.03:.4f}", "Typing error in weight")
duplicate = prices[(prices.date == "2025-10-31") & (prices.ticker == "NORDVIND")]
prices = pd.concat([prices, duplicate]).sort_values(["date", "ticker"], ignore_index=True)

# data/ ends in October 2026. data/new_month/ also has November, for testing the update.
for folder, end in [(DATA, "2026-10-31"), (DATA / "new_month", "2026-11-30")]:
    folder.mkdir(parents=True, exist_ok=True)
    for name, df in [("prices", prices), ("holdings", holdings), ("benchmark", benchmark)]:
        df[df.date <= end].to_csv(folder / f"{name}.csv", index=False)
pd.DataFrame(corrections, columns=["source", "date", "ticker", "corrected_value", "reason"]).to_csv(
    DATA / "corrections.csv", index=False)
