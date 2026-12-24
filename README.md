# Market data integration and exploratory analysis

I used **kdb+ and q** to combine trades collected directly from Gate.io with blockchain transactions from two Osmosis liquidity pools. Using KYVE as a case study, I compared where trading took place, how large trades were and whether price changes in one market could provide an early signal for another.

The challenge was timing. Exchange trades and blockchain swaps arrive at different rates and carry different timestamps. I aligned three price series on a **five-second timeline** to investigate whether our market-making quotes were falling behind.

## Repository contents

| File | Purpose |
| --- | --- |
| [kyve_cex_dex.q](kyve_cex_dex.q) | Data import, volume comparisons, price alignment, wallet summaries and other data analytics |
| [charts/](charts/) | Original study images and the analysis workflow diagram |

## Data flow

[![Market data sources from Gate.io and the Osmosis blockchain combined in q for volume, trade-size, and price-timing analysis](charts/analysis-data-flow.png)](charts/analysis-data-flow.png)

[Editable diagram source](charts/analysis-data-flow.mmd)

[Findings](#what-the-analysis-found) · [Research context](#research-context) · [Data and calculations](#data-and-calculations) · [Running the code](#running-the-q-analysis)

## What the analysis found

### Pool volume sometimes exceeded Gate.io’s

On some days, the two pools together matched or exceeded Gate.io’s trading volume. Looking only at the exchange would have missed a substantial share of KYVE activity.

![Daily USD-equivalent trading volume on Gate.io and the two Osmosis pools](charts/daily-usd-volume.jpg)

The cumulative chart shows how volume built up over time. KYVE/USDC observations start later, so the three totals cover different periods.

![Cumulative recorded USD-equivalent volume from March into April 2024](charts/cumulative-usd-volume.jpg)

### Pool swaps were larger and less frequent

| Market | Average trades per day | Median trades per day | Average trade value | Median trade value |
| --- | --- | --- | --- | --- |
| KYVE/OSMO pool | 148 | 125 | $190 | $59 |
| KYVE/USDC pool | 93 | 84 | $170 | $49 |
| Gate.io | 610 | 560 | $29 | $15 |

The average swap was roughly six times the size of a Gate.io trade. That helps explain how the pools could reach comparable daily volume with far fewer transactions. The figures reflect each source’s available history.

### Price relationships varied across venues

I reviewed 12 selected days at five-second intervals. Gate.io and KYVE/USDC moved together in several observed periods. KYVE/OSMO tracked them less consistently. Some moves appeared to start in one market first, but the review established neither a consistent leader nor a profitable signal.

Gate.io is red, KYVE/USDC dark green and KYVE/OSMO light green.

**April 7** — An abrupt move makes it easier to compare how quickly each market responded.

![Five-second price comparison across Gate.io and the KYVE pools on April 7, 2024](charts/price-example-04.jpg)

**April 17** — A sharp decline offers a second view of how prices adjusted.

![Five-second prices showing the sharp April 17, 2024 decline across Gate.io and the KYVE pools](charts/price-example-08.jpg)

**April 20** shows Gate.io and the USDC pool broadly rising together, while the OSMO series moves differently.

![Gate.io and KYVE/USDC price co-movement alongside a divergent KYVE/OSMO series on April 20, 2024](charts/price-example-11.jpg)

**April 22** — Gate.io and KYVE/USDC rose and then reversed together while KYVE/OSMO followed a different path.

![Five-second prices showing shared movements in Gate.io and KYVE/USDC during April 22, 2024](charts/price-example-13.jpg)

### Operational decision and follow-up

The losses were small relative to the team time needed to develop and test a new signal. We decided to widen the gap between the existing algorithm’s buy and sell quotes, giving us more room for prices to move before we could update them. We planned to review profit and loss (P&L) over the following weeks before committing to further research.

[View all 17 study images](charts/)

## Research context

### Comparing exchange trades with blockchain swaps

[KYVE](https://docs.kyve.network/learn) is a blockchain network for validating and storing historical data. Its native token trades on Gate.io, a centralized exchange (CEX), and on Osmosis, a decentralized exchange (DEX). On Osmosis, traders swap tokens against reserves held in a liquidity pool. Each swap changes the reserves and can move the price.

Gate.io records individual trade times, prices and quantities. The Osmosis export records block times, token amounts and pool identifiers. I converted the block times to UTC and aligned both sources in q. A five-second grid has **17,280 intervals per day**. Many contain no trades, so a gap in observations can look like a delayed price response.

### Why I looked for stale quotes

I usually explore representative trading periods alongside sharp price moves and episodes when we lost money. Seeing how markets respond to the same event helps me decide which patterns warrant statistical testing.

Suppose the pool price rises while our offer on Gate.io stays unchanged. A trader could buy KYVE from us and sell it into the pool if there is enough liquidity and the price difference covers fees and execution costs. Repeated trades against outdated quotes can produce small, persistent losses for a market maker.

I looked for bursts of trading on both venues followed by prices converging. Two trades can fall inside the same five-second interval, and a blockchain timestamp may cover several swaps. To establish whether traders repeatedly took advantage of our quotes, I would need to compare individual transactions, trade direction, pool liquidity and our own executed orders. [Research on identifying CEX–DEX arbitrage](https://drops.dagstuhl.de/entities/document/10.4230/LIPIcs.AFT.2025.26)

## Data and calculations

### Data and coverage

| Source | Records and fields | Coverage in the research |
| --- | --- | --- |
| Gate.io KYVE/USDT | Trade timestamp, price `pt`, quantity `tv`, trading date | Captured history starts March 20, 2024, with a reported April 12–17 gap |
| Osmosis KYVE/OSMO | Swap block time, token amounts, USD valuation, and supplied KYVE price | Source notes describe history from December 2023 through April 2024 |
| Osmosis KYVE/USDC | Same swap fields, identified by `pair_denom` | April 2024 observations, with activity starting around April 4 in the cumulative chart |

The research spans December 1, 2023 through April 30, 2024. Cross-market comparisons depend on overlapping coverage. The April 17 chart falls at the edge of the reported Gate.io gap, so timing on that day deserves particular caution.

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

The analysis requires a q runtime, the historical Gate.io `trade` table and the original Osmosis CSV export. The raw data and collection scripts are external to this repository. Set the CSV path near the top of the script and check that the column order and types match the import statement.

```q
\l kyve_cex_dex.q
Aggr1
Summary
KYVEwallets_usdc
```

- `Aggr1` contains daily KYVE and USD-equivalent volumes, plus percentage shares based on KYVE quantities.
- `Summary` aligns all three price series on the five-second grid.
- `KYVEwallets_usdc` contains swaps for selected wallets after ranking activity by volume and trade count.

Daily filters include April 30. The five-second grid stops at the start of that day. Reproducing the original charts requires the historical inputs.
