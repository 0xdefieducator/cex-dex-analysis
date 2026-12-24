# Market data integration and exploratory analysis

This repository contains kdb+/q analysis code, a research report, and charts comparing trading on a centralized exchange with blockchain-based liquidity pools. Using the specific crypto token, KYVE, as a case study, it combines the two data sources (from the blockchain and centralised exchange) to compare trading activity and explore whether price movements in one market could provide an early signal for another.

## Repository contents

| File | Purpose |
| --- | --- |
| [kyve_cex_dex.q](kyve_cex_dex.q) | Original research workflow for data import, volume comparisons, five-second price alignment, and wallet summaries |
| [reports/kyve-case-study.pdf](reports/kyve-case-study.pdf) | Original delivered findings and chart evidence |
| [charts/](charts/) | Original report images and the analysis workflow diagram |

## Data flow

[![Market data sources from Gate.io and the Osmosis blockchain combined in q for volume, trade-size, and price-timing analysis](charts/analysis-data-flow.png)](charts/analysis-data-flow.png)

[Editable diagram source](charts/analysis-data-flow.mmd)

[Findings](#what-the-analysis-found) · [Research context](#research-context) · [Data and calculations](#data-and-calculations) · [Running the code](#running-the-q-analysis)

## What the analysis found

### Liquidity pools represented substantial trading activity

The report’s daily volume comparisons show that the pools could collectively match or exceed Gate.io on individual days. Centralized exchange activity alone therefore gave an incomplete view of the selected KYVE markets.

![Daily USD-equivalent trading volume on Gate.io and the two Osmosis pools](charts/daily-usd-volume.jpg)

The cumulative comparison shows activity building across the three markets over a longer interval. The KYVE/USDC series begins later, making its shorter observation window visible.

![Cumulative recorded USD-equivalent volume from March into April 2024](charts/cumulative-usd-volume.jpg)

### Pool swaps were larger and less frequent

| Market | Average trades per day | Median trades per day | Average trade value | Median trade value |
| --- | --- | --- | --- | --- |
| KYVE/OSMO pool | 148 | 125 | $190 | $59 |
| KYVE/USDC pool | 93 | 84 | $170 | $49 |
| Gate.io | 610 | 560 | $29 | $15 |

These figures come from the delivered report and reflect different source coverage. Average pool trade values were approximately six times Gate.io’s average, while Gate.io recorded more frequent trades. Together, volume and trade-size statistics explain how lower transaction counts can coexist with substantial trading activity.

### Price timing provided limited evidence for a trading signal

The report reviewed 12 days at five-second intervals. Individual examples suggested one venue sometimes moved first, but the review found no consistent direction, and observed price advantages were small. The evidence supported deferring the use of DEX price movements as a trading input and revisiting the question with broader data, because allocating precious team resources to optimizing for this was not worth it at this time.

![Five-second price comparison illustrating differences in movement across Gate.io and the two pools](charts/price-example-04.jpg)

This was an exploratory visual investigation. The report provides a basis for further research into timing, coverage, and execution costs. Its observations do not establish a statistically validated predictive signal. All 17 original report images, including the market overview and remaining price examples, are available in [charts/](charts/).

## Research context

This project showcases the kdb+/q analysis used to compare KYVE trading on Gate.io with trading in two decentralized liquidity pools. It examines where trading activity occurred, how trade sizes differed, and whether price movements in one market could provide an early signal for another. The work combines data preparation, timestamp alignment, volume analysis, and visual investigation of price movements to inform trading research.

### Markets and data sources

KYVE is a blockchain network for validating and making historical data available, and KYVE is also the name of its native token. The study follows that token across three markets. Gate.io is a centralized exchange where buyers and sellers trade through an operator. The KYVE/USDC and KYVE/OSMO pools on Osmosis allow users to exchange tokens through blockchain-based contracts funded with reserves of both assets. Each swap changes those reserves and can change the pool’s trading price. [KYVE network overview](https://docs.kyve.network/learn)

The underlying transaction data was gathered directly from the centralized exchange and the blockchain. Gate.io trades were stored in the firm’s historical kdb+ database, while Osmosis swap records were exported for import into q. The data collection scripts are not included in this repository.

### Combining the records

The analytical challenge was to combine these different records into a consistent view of trading. Exchange trades contain execution times, prices, and quantities. Blockchain swaps contain block times, pool identifiers, token amounts, and supplied valuations. These events occur at different times and frequencies. I used q to standardize the fields and timestamps, calculate comparable activity measures, and align observed prices into five-second intervals for inspection.

A five-second timeline contains 17,280 intervals per day. The March 20–April 30 comparison window spans 42 days, or 725,760 intervals across which the three price series can be aligned. Many intervals contain no trades. Preserving that distinction is essential when investigating which market moved first. The value of the analysis lies in integrating the sources and handling timing, currency, and coverage consistently.

### Visual exploration and hypothesis development

As a quantitative researcher, I often begin with a visual exploration of the data before developing formal statistical tests. Comparing venues on the same timeline helps build intuition about how their prices move together, where they diverge, and which questions deserve closer investigation. I examine both representative trading periods and unusual events, such as sharp price moves, high volatility, or episodes in which our trading lost money.

One research question is whether counterparties repeatedly trade against our quotes just before prices move in their favour. For example, they might buy from us before the market rises or sell to us before it falls, leaving our subsequent trades or inventory exposed to losses. Examining the sequence of prices and trades can suggest hypotheses about this behaviour, known as adverse selection. Those hypotheses can then be tested across a broader sample. The KYVE study applies this exploratory approach to the relationship between exchange and pool prices, looking for recurring timing patterns that could inform further research.

### Investigating arbitrage against stale quotes

A practical pattern to investigate is closely timed bursts of activity on both the centralized exchange and the decentralized pools. Cross-venue arbitrage involves buying where an asset is cheaper and selling where it is more expensive. If we provide liquidity only on the centralized exchange, active DEX trading and sufficient pool liquidity could allow another trader to exploit our stale quotes—prices that have not yet adjusted to the wider market. Repeatedly buying from an underpriced offer or selling into an overpriced bid could accumulate losses for our market-making operation, provided the price difference covers fees and execution costs.

Five-second intervals provide an initial view of whether price discrepancies coincide with activity across venues and subsequent price convergence. Short-lived sequences can fall within one interval or straddle its boundaries, and traders can delay their offsetting trades. A recurring pattern would therefore motivate closer inspection of transaction-level timestamps, trade direction, pool liquidity, and our own fills to assess whether our quotes were being picked off. The price charts in this study support that initial exploration; confirming the mechanism would require those additional observations. [Research on identifying CEX–DEX arbitrage](https://drops.dagstuhl.de/entities/document/10.4230/LIPIcs.AFT.2025.26)

## Data and calculations

### Data and coverage

| Source | Records and fields | Coverage in the research |
| --- | --- | --- |
| Gate.io KYVE/USDT | Trade timestamp, price `pt`, quantity `tv`, trading date | Captured history starts March 20, 2024, with a reported April 12–17 gap |
| Osmosis KYVE/OSMO | Swap block time, token amounts, USD valuation, and supplied KYVE price | Source notes describe history from December 2023 through April 2024 |
| Osmosis KYVE/USDC | Same swap fields, identified by `pair_denom` | April 2024 observations, with activity starting around April 4 in the report’s cumulative chart |

The original research selects December 1, 2023–April 30, 2024. Comparisons between sources use their overlapping observations. The price investigation reviewed 12 selected days, with examples from March and April. Each chart retains its own observation window.

### Calculations

| Analysis | Work performed | Purpose |
| --- | --- | --- |
| Data preparation | Convert exported block-time strings into UTC timestamps, select common price and volume fields, and separate the two pools | Make exchange trades and blockchain swaps comparable |
| Daily volume | Sum supplied USD swap values and calculate Gate.io trade value as price × quantity | Compare the activity recorded in each market |
| Volume share | Divide a venue group’s volume by combined recorded volume | Show the balance of trading between Gate.io and the selected pools |
| Cumulative volume | Add successive daily volumes within a specified comparison window | Compare how trading activity accumulates over time |
| Trade count and size | Calculate daily counts and average and median transaction values | Distinguish frequent small trades from less frequent larger swaps |
| Price timing | Place observations into five-second intervals and inspect selected periods of high activity | Investigate whether one market consistently precedes another |

The volume-share calculation and historical share chart use KYVE quantities and express shares as percentages. Gate.io’s USDT values are treated as USD-equivalent, following the research convention. Pool prices supplied in the export must use a comparable valuation basis before comparison with Gate.io.

## Running the q analysis

The script follows the original interactive research workflow. Load it in a q analysis process with the historical `trade` table available, after setting the CSV path near the top to the original Osmosis swap export. The CSV must match the positional layout and types used by the import statement.

```q
\l kyve_cex_dex.q

/ Main tables created by the analysis.
Aggr1
Summary
KYVEwallets_usdc
```

The script imports the swap records, parses their UTC block times, separates the USDC and OSMO pools, and selects Gate.io KYVE/USDT trades. The original study bounds are `SD:2023.12.01` and `ED:2024.04.30`. Daily trade filters include both dates; the five-second comparison grid stops before `ED`, following the original calculation.

`Aggr1` contains daily KYVE and USD-equivalent volumes and KYVE-quantity market shares. `Summary` aligns the three price series against the five-second grid. The final section ranks wallets by recorded swap volume and trade count and selects the original research wallets for closer inspection.

The historical database and raw swap export are required to rerun the analysis. The script retains the original joins, missing-value treatment, timestamp helper, and research queries, with scratchpad experiments removed. The report figures remain the original delivered evidence. Execution verification requires a valid q runtime and the historical inputs.
