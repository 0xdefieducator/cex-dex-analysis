// **************************************************************************************************************************************
//                  KYVE CEX vs. DEX ANALYSIS
// **************************************************************************************************************************************

//load KYVE dexdata csv from `:/home/hdb/jimmy/
KYVEdexdata: ("*i*siissssifsfsffsfff"; enlist[","]) 0: `$":/home/hdb/jimmy/kyvedexdata.csv";

//create function to convert string to timestamp data type
ts.converter:{[t]
 "P"$26#t
}

//apply function to each row of column Block_time from table to create a timestamp column
KYVEdexdata: update ts: ts.converter'[block_time] from KYVEdexdata;

//rename column type to side so that it's usable, and select relevant columns only
KYVEdexdata: `event_id`block_height`block_time`execution_phase`transaction_idx`event_idx`transaction_hash`osmo_address`kyve_address`side`pool_id`tokens_in_amount`tokens_in_denom`tokens_out_amount`tokens_out_denom`kyve_amount`swap_amount_usd`pair_denom`pair_amount`coingecko_kyve_price`pair_kyve_price`ts xcol KYVEdexdata;
KYVEdexdata1: select ts, side, kyve_address, tokens_in_denom, tokens_in_amount, tokens_out_denom, tokens_out_amount, kyve_amount, swap_amount_usd, pair_denom, pair_amount, coingecko_kyve_price, pair_kyve_price from KYVEdexdata;

//separate data by liquidity pools into OSMO and USDC
KYVEOSMO:select from KYVEdexdata1 where pair_denom=`OSMO;                               // avg # of trades per day: 148, med 125 ---- 5 months of data
KYVEUSDC:select from KYVEdexdata1 where pair_denom=`USDC;                               // avg # of trades per day: 93, med 84 ---- ONLY MONTH OF APRIL
SD:2023.12.01;
ED:2024.04.30;
KYVEtrade: select from trade where date within (SD;ED), sym=`KYVEUSDT, ex=`GATEIO; // avg # of trades per day: 610, med 560

// calculate delta between DEX & CEX data for each timestamp

A: select from KYVEUSDC where ts.date within (SD;ED);   // KYVE dex data USDC pool
A: select ts, date:ts.date, pxDEX_usdc:pair_kyve_price, volDEX_usdc:kyve_amount, volusdDEX_usdc:swap_amount_usd, pxCG:coingecko_kyve_price from A;

B: select ts, date, pt, tv from KYVEtrade where ts.date within (SD;ED);   // KYVE Gateio data
B: `ts`date`pxGATE`volGATE xcol B;
B: update volusdGATE: (pxGATE*volGATE) from B;

C: select from KYVEOSMO where ts.date within (SD;ED);   // KYVE dex data OSMO pool
C: select ts, date:ts.date, osmo_pxDEX:pair_kyve_price, osmo_volDEX:kyve_amount, osmo_volusdDEX:swap_amount_usd, osmo_pxCG:coingecko_kyve_price from C;

//______________________________________________________________________________________________________________________________________________________________________________________
// Comparing DEX vs. CEX volumes

A1: select sumvolDEX_usdc: sum volDEX_usdc, sumvolusdDEX_usdc: sum volusdDEX_usdc by date from A where date within (SD;ED);
B1: select sumvolCEX: sum volGATE, sumvolusdCEX: sum volusdGATE by date from B where date within (SD;ED);
C1: select sumvolDEX_osmo: sum osmo_volDEX, sumvolusdDEX_osmo: sum osmo_volusdDEX by date from C where date within (SD;ED);
Aggr1: B1 lj C1 lj A1;
Aggr1: update 0^sumvolDEX_usdc, 0^sumvolusdDEX_usdc, 0^sumvolDEX_osmo, 0^sumvolusdDEX_osmo from Aggr1;
Aggr1: update pct_DEXs: ((sumvolDEX_usdc+sumvolDEX_osmo)%(sumvolDEX_usdc+sumvolDEX_osmo+sumvolCEX))*100, pct_CEX: ((sumvolCEX)%(sumvolDEX_usdc+sumvolDEX_osmo+sumvolCEX))*100 from Aggr1;
Aggr1

//cumulative volume (usd)
select date, sums sumvolusdDEX_usdc, sums sumvolusdDEX_osmo, sums sumvolusdCEX from Aggr1 where date within (2024.04.04;2024.04.23)
select date, sums sumvolusdDEX_osmo, sums sumvolusdCEX from Aggr1 where date within (2024.03.20;2024.04.27)
//Daily usd volume gateio vs. usdc vs. osmo LPs
select date, sumvolusdCEX, sumvolusdDEX_osmo, sumvolusdDEX_usdc from Aggr1

//Combined DEX 24hr Vol vs. CEX vol in percent
select date, pct_DEXs, pct_CEX from Aggr1 where date<2024.04.23

select avg swap_amount_usd from select avg swap_amount_usd  from KYVEdexdata1 where pair_denom=`USDC
KYVEtrade: update volusd: pt*tv from KYVEtrade;
select med volusd from KYVEtrade
//______________________________________________________________________________________________________________________________________________________________________________________

// CREATE A STUB TABLE to use for a leftjoin
A0: ([] round_time: "z"$(("z"$SD) + (0D00:00:05 * til ((ED-SD)*17280))));       // // 17280 * 5 = 86400

//FUNCTION to round timestamps         / x is your timestamp       / y is the timebucket (in seconds)
.time.round:{
    :"z"$+[`date$x;`time$1e3*y*`int$%[`time$x;y*1e3]];
 };

//Take KYVEUSDC table and round up to nearest second
A[`round_time]:{.time.round[x;5]} each A[`ts];
B[`round_time]:{.time.round[x;5]} each B[`ts];
C[`round_time]:{.time.round[x;5]} each C[`ts];

//put column in the front
A:`round_time xcols A;
B:`round_time xcols B;
C:`round_time xcols C;

//key table
A: 1!A;
B: 1!B;
C: 1!C;

//delete fluff
A: delete ts, date from A;
B: delete ts, date from B;
C: delete ts, date from C;

Summary0: A0 lj A;
Summary1:Summary0 lj B;
Summary: Summary1 lj C;

`round_time xasc select round_time, pxDEX_usdc, pxGATE, osmo_pxDEX from Summary where round_time.date =2024.04.08

//LOOKING AT INDIVIDUAL WALLETS WHO SPENT THE MOST TIME BUYING/SELLING (BY VOLUME & COUNT)
// OSMO Top Wallets
`sumvol xdesc update ratio: sumvol%trades from select sumvol:sum swap_amount_usd, trades: count i by kyve_address from KYVEdexdata where pair_denom=`OSMO, ts.date within (2024.04.04;2024.04.23)

// USDC Top Wallets
`sumvol xdesc update ratio: sumvol%trades from select sumvol:sum swap_amount_usd, trades: count i by kyve_address from KYVEdexdata where pair_denom=`USDC, ts.date within (2024.04.04;2024.04.23)

// Select those wallets
wallets_usdc:`kyve17qdmjdumw4xawam4g46gtwzle5rd4zwyk4j2lt`kyve1asnpdj6w97zy26cc9t6ynvcq8p6eduwlnse5gqnsnnvfc7qhrfcsruuh8s`kyve1pe3ga0d6f08pczexdlw9w30zpw770kl98dpultltjy5sjzc4vjqqsvxags`kyve1xfjpq04v6dausmdkchlcrkjhz0ertmtatvy8c2z7cartdvtqx9wspayj2x

// Create a table with Wallets
KYVEwallets_usdc: select from KYVEdexdata1 where pair_denom=`USDC, kyve_address in wallets_usdc;
