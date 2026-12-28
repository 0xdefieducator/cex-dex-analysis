# Comparing exchange and blockchain trading data with kdb+/q

I used kdb+/q to combine trades collected directly from Gate.io with blockchain transactions from two Osmosis liquidity pools. This repository shows an example of the analysis I carried out at a high-frequency trading and market-making firm: preparing data from different sources, comparing trading activity, and investigating how prices moved across markets.

## Repository contents

| File | Purpose |
| --- | --- |
| [CEX/DEX analysis script](kyve_cex_dex.q) | Data import, volume comparisons, price alignment, wallet summaries and other data analytics |
| [Case study report](reports/kyve-case-study.pdf) | The historical analysis and supporting discussion |
| [charts/](charts/) | Original study images and the analysis workflow diagram |

## Data flow

[![Market data sources from Gate.io and the Osmosis blockchain combined in q for volume, trade-size, and price-timing analysis](charts/analysis-data-flow.png)](charts/analysis-data-flow.png)

[Editable diagram source](charts/analysis-data-flow.mmd)

[Example charts](#what-the-analysis-looks-like) · [Study context](#study-context) · [Data and calculations](#data-and-calculations) · [Code notes](#code-and-reproduction-notes)

## What the analysis looks like

These examples show the comparisons I used to understand trading activity and identify periods worth investigating more closely. The historical report is linked above.

### Daily trading volume

USD-equivalent volume on Gate.io and in the two Osmosis pools. Comparing the sources establishes how much activity an exchange-only analysis would capture.

![Daily USD-equivalent trading volume on Gate.io and the two Osmosis pools](charts/daily-usd-volume.jpg)

### Cumulative trading volume

Daily volumes added over time. The KYVE/USDC observations start later, so the totals reflect different coverage periods.

![Cumulative recorded USD-equivalent volume from March into April 2024](charts/cumulative-usd-volume.jpg)

### Share of recorded trading activity

Gate.io’s share compared with the two selected pools combined, calculated from KYVE quantities. This complements the absolute volume comparisons.

![Daily shares of recorded KYVE trading volume on Gate.io and the selected Osmosis pools](charts/daily-volume-share.jpg)

### Prices aligned across markets

Prices placed on a 5-sec timeline for April 7, 2024. Gate.io is red, KYVE/USDC dark green, and KYVE/OSMO light green. I used selected price moves to inspect how markets responded to the same event and develop questions for further testing.

![Five-second price comparison across Gate.io and the KYVE pools on April 7, 2024](charts/price-example-04.jpg)

[View all study images](charts/)

## Study context

### Why combine exchange trades and blockchain swaps?

[KYVE](https://docs.kyve.network/learn) is a blockchain network for validating and storing historical data. Its native token trades on Gate.io, a centralized exchange (CEX), and on Osmosis, a decentralized exchange (DEX). On Osmosis, traders swap tokens against reserves held in a liquidity pool. Each swap changes the reserves and can move the price.

I compared daily volumes, trade counts, and average and median trade sizes to understand where trading took place and how activity differed between venues. These comparisons provided context for investigating whether our market-making quotes were falling behind price moves elsewhere.

Gate.io records individual trade times, prices and quantities. The Osmosis export records block times, token amounts and pool identifiers. I converted the block times to UTC and aligned both sources in q. A 5-sec grid has **17,280 intervals per day**. Many contain no trades, so a gap in observations can look like a delayed price response.

### Why I looked for stale quotes

I explored representative trading periods alongside sharp price moves and episodes when we lost money. Seeing how markets responded to the same event helped me decide which patterns warranted statistical testing. The work also informed whether to spend more time developing a signal or adjust the existing algorithm’s quote spacing and monitor performance.

Suppose the pool price rises while our offer on Gate.io stays unchanged. A trader could buy KYVE from us and sell it into the pool if there is enough liquidity and the price difference covers fees and execution costs. Repeated trades against outdated quotes can produce small, persistent losses for a market maker.

I looked for bursts of trading on both venues followed by prices converging. Two trades can fall inside the same 5-sec interval, and a blockchain timestamp may cover several swaps. To establish whether traders repeatedly took advantage of our quotes, I would need to compare individual transactions, trade direction, pool liquidity and our own executed orders. [Research on identifying CEX–DEX arbitrage](https://drops.dagstuhl.de/entities/document/10.4230/LIPIcs.AFT.2025.26)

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
| Price timing | Place observations into 5-sec intervals and inspect selected periods of high activity | Investigate whether one market consistently precedes another |

The volume-share calculation and historical share chart use KYVE quantities and express shares as percentages. Gate.io’s USDT values are treated as USD-equivalent, following the research convention. Pool prices supplied in the export must use a comparable valuation basis before comparison with Gate.io.

## Code and reproduction notes

The analysis requires a q runtime, the historical Gate.io `trade` table and the original Osmosis CSV export. The raw data and collection scripts are external to this repository. Set the CSV path near the top of the script and check that the column order and types match the import statement.

```q
\l kyve_cex_dex.q
Aggr1
Summary
KYVEwallets_usdc
```

- `Aggr1` contains daily KYVE and USD-equivalent volumes, plus percentage shares based on KYVE quantities.
- `Summary` aligns all three price series on the 5-sec grid.
- `KYVEwallets_usdc` contains swaps for selected wallets after ranking activity by volume and trade count.

Daily filters include April 30. The 5-sec grid stops at the start of that day. Reproducing the original charts requires the historical inputs.
