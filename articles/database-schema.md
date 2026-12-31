# Database schema

``` r

library(opr)
```

These are the main tables for research. The `hscic` dataset has many
more (around 194), list them all with:

``` r

con <- connect_bq()
DBI::dbListTables(con)
```

Each table has a five-row sample in the package, e.g.,
`practices_sample`, so you can look at the data without a connection.
The column descriptions also show the keys for joining, see [Join
tables](https://bennettoxford.github.io/opr/articles/join-tables.md).

## `normalised_prescribing`

A cleaned-up version of the [English prescribing data
(EPD)](https://www.nhsbsa.nhs.uk/prescription-data/prescribing-data/english-prescribing-data-epd)
published by the NHS Business Services Authority, updated monthly. This
is the table you will usually want. Query it with
[`get_normalised_prescribing()`](https://bennettoxford.github.io/opr/reference/get_normalised_prescribing.md).

| Column | Description |
|:---|:---|
| `sha` | String, specifying the Strategic Health Authority code (e.g., `QHM`) |
| `regional_team` | String, specifying the regional team code (e.g., `Y63`). Key for joining to `regional_teams$code` |
| `stp` | String, specifying the Sustainability and Transformation Partnership code (e.g., `QHM`) |
| `pct` | String, specifying the Primary Care Trust code (e.g., `16C`) |
| `practice` | String, specifying the practice code (e.g., `A81001`). Key for joining to `practices$code` |
| `bnf_code` | String, specifying the British National Formulary (BNF) code (e.g., `0408010W0BBAKA1`) |
| `bnf_name` | String, specifying the British National Formulary (BNF) drug name (e.g., `Epilim Chrono 300 tablets`) |
| `items` | Integer, specifying the number of items (one item = one appearance on a prescription) |
| `net_cost` | Numeric, specifying the cost according to the Drug Tariff |
| `actual_cost` | Numeric, specifying the actual cost after adjustments for bulk purchases, out of pocket expenses, etc. This is the cost field usually used in analyses |
| `quantity` | Numeric, specifying the number of pills/grams/millilitres/dressings/ampoules prescribed |
| `month` | Date-time, specifying the prescribing month |

Table 1: Columns in the `normalised_prescribing` table.

``` r

normalised_prescribing_sample
#> # A tibble: 5 × 12
#>   sha   regional_team stp   pct   practice bnf_code      bnf_name items net_cost
#>   <chr> <chr>         <chr> <chr> <chr>    <chr>         <chr>    <int>    <dbl>
#> 1 Q44   Y62           QYG   12F   N85625   0302000ABBBA… Fostair…    30    880. 
#> 2 Q44   Y62           QYG   02E   N81089   0401020K0AAA… Diazepa…    63     48.8
#> 3 Q44   Y62           QYG   12F   N85012   0302000K0BHA… DuoResp…    33   1079. 
#> 4 Q44   Y62           QYG   27D   Y03882   23804708006   Proshie…    55    449. 
#> 5 Q44   Y62           QYG   12F   N85054   0205052N0AAA… Losarta…    22     33.3
#> # ℹ 3 more variables: actual_cost <dbl>, quantity <dbl>, month <dttm>
```

## `practices`

GP practice details including addresses and organisational information,
updated monthly. Contains the latest month’s data only, but includes
closed practices. Query it with
[`get_practices()`](https://bennettoxford.github.io/opr/reference/get_practices.md).

| Column | Description |
|:---|:---|
| `code` | String, specifying the practice code (e.g., `E82084`). Key for joining to `normalised_prescribing$practice` and `practice_statistics$practice` |
| `name` | String, specifying the practice name (e.g., `HATFIELD ROAD SURGERY`) |
| `address1` to `address5` | String, specifying the address lines |
| `postcode` | String, specifying the practice postcode (e.g., `AL1 3HD`) |
| `location` | String, specifying the location of the practice in WGS84 format |
| `ccg_id` | String, specifying the Clinical Commissioning Group identifier (e.g., `06N`) |
| `pcn_id` | String, specifying the Primary Care Network identifier (e.g., `U73966`) |
| `setting` | Integer, specifying the practice setting code (e.g., `4` for GP Practice). See `practice_settings` for all codes |
| `close_date` | String, specifying the date the practice closed |
| `join_provider_date` | String, specifying the date the practice joined its CCG |
| `leave_provider_date` | String, specifying the date the practice left its CCG (or closed) |
| `open_date` | String, specifying the date the practice opened |
| `status_code` | String, specifying the practice status code (e.g., `A` for Active). See `practice_statuses` for all codes |

Table 2: Columns in the `practices` table.

``` r

practices_sample
#> # A tibble: 5 × 17
#>   code   name     address1 address2 address3 address4 address5 postcode location
#>   <chr>  <chr>    <chr>    <chr>    <chr>    <chr>    <chr>    <chr>    <chr>   
#> 1 A81001 THE DEN… HEALTH … LAWSON … <NA>     STOCKTO… <NA>     TS18 1HU 0101000…
#> 2 A81002 QUEENS … FARRER … <NA>     <NA>     STOCKTO… <NA>     TS18 2AW 0101000…
#> 3 A81003 VICTORI… HEALTH … VICTORI… <NA>     HARTLEP… <NA>     TS26 8DB 0101000…
#> 4 A81004 ACKLAM … TRIMDON… ACKLAM   <NA>     MIDDLES… <NA>     TS5 8SB  0101000…
#> 5 A81005 SPRINGW… RECTORY… <NA>     <NA>     GUISBOR… <NA>     TS14 7DJ 0101000…
#> # ℹ 8 more variables: ccg_id <chr>, pcn_id <chr>, setting <int>,
#> #   close_date <chr>, join_provider_date <chr>, leave_provider_date <chr>,
#> #   open_date <chr>, status_code <chr>
```

## `practice_statistics`

Practice-level patient counts by age and gender, updated monthly.
Contains the latest month’s data only. Also contains population
weightings used to compare prescribing across practices with different
patient populations (STAR-PU and ASTRO-PU).

| Column | Description |
|:---|:---|
| `month` | Date-time, specifying the month the statistics were recorded |
| `male_0_4` to `female_75_plus` | Integer, specifying the count of patients by gender and age band (e.g., `male_0_4` is the number of male patients aged 0 to 4) |
| `total_list_size` | Integer, specifying the total number of patients registered at the practice |
| `astro_pu_cost` | Numeric, specifying the ASTRO-PU (Age, Sex, and Temporary Resident Originated Prescribing Units) cost weighting |
| `astro_pu_items` | Numeric, specifying the ASTRO-PU items weighting |
| `star_pu` | String, specifying the STAR-PU (Specific Therapeutic group Age-sex Related Prescribing Units) weightings, stored as JSON |
| `pct_id` | String, specifying the Primary Care Trust identifier (e.g., `08G`) |
| `practice` | String, specifying the practice code (e.g., `E86005`). Key for joining to `practices$code` |

Table 3: Columns in the `practice_statistics` table.

``` r

practice_statistics_sample
#> # A tibble: 5 × 25
#>   month               male_0_4 female_0_4 male_5_14 male_15_24 male_25_34
#>   <dttm>                 <int>      <int>     <int>      <int>      <int>
#> 1 2017-07-01 00:00:00       12         12        27         45         81
#> 2 2017-07-01 00:00:00      106         67       172        177        374
#> 3 2017-07-01 00:00:00      145        159       442        436        478
#> 4 2017-07-01 00:00:00      224        206       510        395        723
#> 5 2017-07-01 00:00:00      288        222       700        465        738
#> # ℹ 19 more variables: male_35_44 <int>, male_45_54 <int>, male_55_64 <int>,
#> #   male_65_74 <int>, male_75_plus <int>, female_5_14 <int>,
#> #   female_15_24 <int>, female_25_34 <int>, female_35_44 <int>,
#> #   female_45_54 <int>, female_55_64 <int>, female_65_74 <int>,
#> #   female_75_plus <int>, total_list_size <int>, astro_pu_cost <dbl>,
#> #   astro_pu_items <dbl>, star_pu <chr>, pct_id <chr>, practice <chr>
```

## `regional_teams`

Names and open/close dates for regional teams.

| Column | Description |
|:---|:---|
| `code` | String, specifying the regional team code (e.g., `Y57`). Key for joining to `normalised_prescribing$regional_team` |
| `name` | String, specifying the regional team name (e.g., `SOUTH OF ENGLAND COMMISSIONING REGION`) |
| `open_date` | Date, specifying the date the regional team opened |
| `close_date` | Date, specifying the date the regional team closed, `NA` if still open |

Table 4: Columns in the `regional_teams` table.

``` r

regional_teams_sample
#> # A tibble: 5 × 4
#>   code  name                                              open_date  close_date
#>   <chr> <chr>                                             <date>     <date>    
#> 1 Y54   NORTH OF ENGLAND COMMISSIONING REGION             2012-10-01 2019-03-31
#> 2 Y55   MIDLANDS AND EAST OF ENGLAND COMMISSIONING REGION 2012-10-01 2019-03-31
#> 3 Y56   LONDON COMMISSIONING REGION                       2012-10-01 NA        
#> 4 Y57   SOUTH OF ENGLAND COMMISSIONING REGION             2012-10-01 2018-03-31
#> 5 Y58   SOUTH WEST COMMISSIONING REGION                   2018-04-01 NA
```
