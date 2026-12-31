# Get started

The `get_*()` functions in `opr` return a query, not data. Add `dplyr`
steps like
[`filter()`](https://dplyr.tidyverse.org/reference/filter.html) and
[`select()`](https://dplyr.tidyverse.org/reference/select.html) first,
then call
[`collect()`](https://dplyr.tidyverse.org/reference/compute.html) to
download the result.

## Installation

Install the package from GitHub:

``` r

# install.packages("pak")
pak::pak("bennettoxford/opr")
```

Load the packages used in this guide:

``` r

library(opr)
library(dplyr)
```

## Connect

You need to set up your BigQuery access first, see [Connect to
BigQuery](https://bennettoxford.github.io/opr/articles/connect-bigquery.md).

``` r

con <- connect_bq()
```

## Get practices

[`get_practices()`](https://bennettoxford.github.io/opr/reference/get_practices.md)
queries the `practices` table. You can filter by `setting` and
`status_code`, and add labels for both. Here is a five-row sample, see
[Database
schema](https://bennettoxford.github.io/opr/articles/database-schema.md)
for all columns:

``` r

practices_sample |>
  select(code, name, postcode, setting, status_code)
#> # A tibble: 5 × 5
#>   code   name                       postcode setting status_code
#>   <chr>  <chr>                      <chr>      <int> <chr>      
#> 1 A81001 THE DENSHAM SURGERY        TS18 1HU       4 A          
#> 2 A81002 QUEENS PARK MEDICAL CENTRE TS18 2AW       4 A          
#> 3 A81003 VICTORIA MEDICAL PRACTICE  TS26 8DB       4 B          
#> 4 A81004 ACKLAM MEDICAL CENTRE      TS5 8SB        4 A          
#> 5 A81005 SPRINGWOOD SURGERY         TS14 7DJ       4 A
```

The labels come from lookup tables in the package:

``` r

practice_settings
#> # A tibble: 24 × 2
#>    setting setting_label           
#>      <int> <chr>                   
#>  1       0 Other                   
#>  2       1 WIC Practice            
#>  3       2 OOH Practice            
#>  4       3 WIC + OOH Practice      
#>  5       4 GP Practice             
#>  6       8 Public Health Service   
#>  7       9 Community Health Service
#>  8      10 Hospital Service        
#>  9      11 Optometry Service       
#> 10      12 Urgent & Emergency Care 
#> # ℹ 14 more rows

practice_statuses
#> # A tibble: 6 × 2
#>   status_code status_code_label
#>   <chr>       <chr>            
#> 1 A           Active           
#> 2 B           Retired          
#> 3 C           Closed           
#> 4 D           Dormant          
#> 5 P           Proposed         
#> 6 U           Unknown
```

Get all standard GP practices (setting code 4) with labels:

``` r

get_practices(
  con,
  add_setting_labels = TRUE,
  filter_setting = 4,
  add_status_code_labels = TRUE
) |>
  select(code, name, setting_label, status_code_label) |>
  collect()
```

Use [`show_query()`](https://dplyr.tidyverse.org/reference/explain.html)
to see the SQL:

``` r

get_practices(con, add_setting_labels = TRUE, filter_setting = 4) |>
  select(code, name, setting_label) |>
  show_query()
#> <SQL>
#> SELECT
#>   `code`,
#>   `name`,
#>   CASE
#> WHEN (`setting` = 0) THEN 'Other'
#> WHEN (`setting` = 1) THEN 'WIC Practice'
#> WHEN (`setting` = 2) THEN 'OOH Practice'
#> WHEN (`setting` = 3) THEN 'WIC + OOH Practice'
#> WHEN (`setting` = 4) THEN 'GP Practice'
#> WHEN (`setting` = 8) THEN 'Public Health Service'
#> WHEN (`setting` = 9) THEN 'Community Health Service'
#> WHEN (`setting` = 10) THEN 'Hospital Service'
#> WHEN (`setting` = 11) THEN 'Optometry Service'
#> WHEN (`setting` = 12) THEN 'Urgent & Emergency Care'
#> WHEN (`setting` = 13) THEN 'Hospice'
#> WHEN (`setting` = 14) THEN 'Care Home / Nursing Home'
#> WHEN (`setting` = 15) THEN 'Border Force'
#> WHEN (`setting` = 16) THEN 'Young Offender Institution'
#> WHEN (`setting` = 17) THEN 'Secure Training Centre'
#> WHEN (`setting` = 18) THEN 'Secure Children\'s Home'
#> WHEN (`setting` = 19) THEN 'Immigration Removal Centre'
#> WHEN (`setting` = 20) THEN 'Court'
#> WHEN (`setting` = 21) THEN 'Police Custody'
#> WHEN (`setting` = 22) THEN 'Sexual Assault Referral Centre (SARC)'
#> WHEN (`setting` = 24) THEN 'Other - Justice Estate'
#> WHEN (`setting` = 25) THEN 'Prison'
#> WHEN (`setting` = 26) THEN 'Primary Care Network'
#> WHEN (`setting` = 27) THEN 'Independent Pharmacy'
#> END AS `setting_label`
#> FROM `practices`
#> WHERE (`setting` IN (4.0))
```

## Get normalised prescribing

[`get_normalised_prescribing()`](https://bennettoxford.github.io/opr/reference/get_normalised_prescribing.md)
queries the `normalised_prescribing` table. The full table is very
large, so filter by BNF code and month before collecting. Here is a
five-row sample:

``` r

normalised_prescribing_sample |>
  select(month, practice, bnf_code, bnf_name, items, quantity)
#> # A tibble: 5 × 6
#>   month               practice bnf_code        bnf_name           items quantity
#>   <dttm>              <chr>    <chr>           <chr>              <int>    <dbl>
#> 1 2016-12-01 00:00:00 N85625   0302000ABBBAAAA Fostair NEXThaler…    30       30
#> 2 2016-12-01 00:00:00 N81089   0401020K0AAAHAH Diazepam 2mg tabl…    63     1822
#> 3 2016-12-01 00:00:00 N85012   0302000K0BHAAAM DuoResp Spiromax …    33       36
#> 4 2016-12-01 00:00:00 Y03882   23804708006     Proshield Foam & …    55    15980
#> 5 2016-12-01 00:00:00 N85054   0205052N0AAADAD Losartan 100mg ta…    22      896
```

Get prescribing data for two BNF codes between January and March 2023:

``` r

get_normalised_prescribing(
  con,
  bnf_codes = c("0408010W0BBAKA1", "0601022B0AAASAS"),
  start_date = "2023-01-01",
  end_date = "2023-03-01"
) |>
  collect()
```

End a code with `%` to match everything that starts with it. For
example, the first nine characters of a BNF code identify the chemical,
so `"0601022B0%"` gets all metformin hydrochloride presentations:

``` r

get_normalised_prescribing(
  con,
  bnf_codes = "0601022B0%",
  start_date = "2023-01-01",
  end_date = "2023-03-01"
) |>
  collect()
```

## Next steps

Datasets:

- [Database
  schema](https://bennettoxford.github.io/opr/articles/database-schema.md)

How-to guides:

- [Connect to
  BigQuery](https://bennettoxford.github.io/opr/articles/connect-bigquery.md)
- [Join
  tables](https://bennettoxford.github.io/opr/articles/join-tables.md)
