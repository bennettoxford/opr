# OpenPrescribing in R <a href="https://bennettoxford.github.io/opr/"><img src="man/figures/logo.png" align="right" height="139" alt="opr website" /></a>

<!-- badges: start -->
[![R-CMD-check](https://github.com/bennettoxford/opr/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/bennettoxford/opr/actions/workflows/R-CMD-check.yaml)
<!-- badges: end -->

The `opr` package helps researchers access and analyse the [OpenPrescribing.net](https://openprescribing.net/) BigQuery database in R.
Instead of writing SQL, you can use [`dplyr`](https://dplyr.tidyverse.org/).

## Installation

You can install the development version of `opr` from GitHub:

```r
# install.packages("pak")
pak::pak("bennettoxford/opr")
```

To install `opr` on Windows, you may need to install the latest version of [Rtools](https://cran.r-project.org/bin/windows/Rtools/) that matches your current version of R to build the package from source.

## Usage

You'll need BigQuery credentials, see [Connect to BigQuery](https://bennettoxford.github.io/opr/articles/connect-bigquery.html) for setup instructions.

```r
library(opr)
library(dplyr)

con <- connect_bq()

# Standard GP practices (setting code 4) with descriptive labels
get_practices(con, filter_setting = 4, add_setting_labels = TRUE) |>
  collect()

# Prescribing of metformin 500mg MR tablets in early 2023
get_normalised_prescribing(
  con,
  bnf_codes = "0601022B0AAASAS",
  start_date = "2023-01-01",
  end_date = "2023-03-01"
) |>
  collect()
```

The `get_*()` functions return a query that runs in BigQuery; nothing is downloaded until you call `collect()`.
See [Getting started](https://bennettoxford.github.io/opr/articles/opr.html) for more details.

## For developers

See [DEVELOPERS.md](DEVELOPERS.md).
