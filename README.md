# Automated fund performance report (Excel, Power Query, VBA)

An Excel model that imports fund data, checks it for errors, calculates return and risk against a benchmark, and saves a one-page monthly report as a PDF. One button runs the whole process.

> **All data is simulated.** The fund, the companies, the prices and the weights are fictional. The results say nothing about real investments.

![The report page for October 2026](reports/report.png)

## Result

From October 2023 to October 2026 the fund returned 45.0% against 30.9% for the benchmark, but with higher risk: volatility was 15.5% against 11.9%, tracking error 7.8% and beta 1.13. About a quarter of the average active return comes from the higher beta. The rest is not statistically different from zero with only 36 months of data, so the figures do not show that the fund is better than its benchmark.

## How the model works

1. **Power Query** imports CSV files with prices, weights and benchmark. Known errors are corrected from a separate file with a reason for each, so the raw data is never changed.
2. **The Checks sheet** counts missing prices, duplicates, months where the weights do not sum to 100%, price jumps above 40%, different end dates and stocks the model does not know. It shows the count before and after corrections.
3. **The Calculations sheet** finds monthly and cumulative return, active return, excess return, drawdown and each stock's contribution to the month's return.
4. **A VBA macro** refreshes the data and saves the report as a PDF. It stops if a check fails, or if the written comment belongs to another month.

The numbers are automatic, but a person has to read them and write the comment before the report can be saved.

## Method

| Measure | Definition |
|---|---|
| Monthly fund return | Weight at the end of the previous month × the stock's return in the month, summed over all stocks |
| Cumulative return | Monthly returns compounded (geometric) |
| Volatility | Standard deviation of monthly returns × √12 |
| Tracking error | Standard deviation of monthly active return × √12 |
| Beta | Covariance of the fund's and the benchmark's excess return divided by the variance of the benchmark's |
| Sharpe ratio | Average excess return divided by its standard deviation × √12 |
| Maximum drawdown | Largest fall from an earlier peak in cumulative return |

The weights come from the end of the month before, because the month's own closing weights are not known when the month begins.

## Files

| File | Contents |
|---|---|
| `Fund report.xlsm` | The model |
| `data/prices.csv` | Month-end price for 8 stocks. Dividends are included in the price |
| `data/holdings.csv` | Each stock's month-end weight in the fund (0.16 = 16%) |
| `data/benchmark.csv` | Benchmark index and risk-free rate p.a. for the following month |
| `data/corrections.csv` | Corrections to prices and weights, with a reason |
| `data/new_month/` | The same files with November 2026 added, for testing the update |
| `power-query/` | The Power Query code as text |
| `vba/Report.bas` | The macro as text |
| `reports/` | The reports for October and November 2026 |
| `scripts/simulate_data.py` | The script that simulates the data |

Four errors were planted in the data on purpose: a missing price, a decimal error, a duplicate row and a wrong weight. The Checks sheet finds all four in the raw data.

## How to run it

1. Download the repo and open `Fund report.xlsm` in Excel. Allow macros.
2. Go to Data > Get Data > Data Source Settings and change the file paths to your own `data` folder.
3. Press **Refresh and save PDF** on the Report sheet. The PDF is saved in `reports/`.
4. To test a new month, copy the files from `data/new_month/` into `data/` and press the button again. The macro refreshes the figures and stops until the comment and its date have been updated.

Built and tested in Excel for Mac 16.116.3. It has not been tested on Windows.

## Limitations

- The data is simulated, so the model has not been tested on a real data source.
- Returns are before costs and tax, and there are no flows in or out of the fund.
- The measures rest on 36 months of data and are therefore uncertain. Scaling by √12 assumes that monthly returns are uncorrelated.
- The stocks are typed in as column headers. A new stock triggers a check but has to be added by hand.
- New errors in the data are caught, but the correction has to be added by hand in `corrections.csv`.

## Help along the way

I built the workbook myself, step by step, with Claude as a tutor. Claude made the simulated data and the script behind it, and helped with the design, the formulas, the macro and this README.
